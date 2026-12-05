#!/usr/bin/env bash

# I use a newer clang toolchain which kleaf doesn't like as the build workspace
# is based on "main-kernel-build-2023" which expects files like register.bzl/...
# to exist, but newer toolchains don't ship with these files. So this is the workaround

set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
common_dir=$(dirname -- "${script_dir}")
workspace_dir=$(dirname -- "${common_dir}")

clang_dir="${workspace_dir}/prebuilts/clang/host/linux-x86"
kleaf_dir="${clang_dir}/kleaf"

if [[ ! -d "${clang_dir}" ]];
  then
    echo "::error::Clang prebuilts directory not found"
    exit 1
fi

shopt -s nullglob

if [[ ! -f "${kleaf_dir}/register.bzl" ]];
  then
    legacy_archive=$(mktemp)
    legacy_dir=$(mktemp -d)

    trap 'rm -f "${legacy_archive}"; rm -rf "${legacy_dir}"' EXIT

    curl --fail --location --silent --show-error \
      --output "${legacy_archive}" \
      'https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/heads/main-kernel-build-2023/kleaf.tar.gz'

    tar -xzf "${legacy_archive}" -C "${legacy_dir}"

    if [[ ! -f "${legacy_dir}/register.bzl" ]];
      then
        echo "::error::Legacy Kleaf archive does not contain register.bzl"
        exit 1
    fi

    mkdir -p "${kleaf_dir}"

    for legacy_file in "${legacy_dir}"/*.bzl "${legacy_dir}"/BUILD.bazel;
      do
        file_name="${legacy_file##*/}"

        if [[ "${file_name}" != versions.bzl ]];
          then cp "${legacy_file}" "${kleaf_dir}/${file_name}"
        fi
    done
fi

build_constants="${common_dir}/build.config.constants"
if [[ ! -f "${build_constants}" ]];
  then
    echo "::error::${build_constants} is missing"
    exit 1
fi

build_version=$(sed -n 's/^CLANG_VERSION=//p' "${build_constants}")
if [[ ! "${build_version}" =~ ^r[0-9]+[a-z]?$ ]];
  then
    echo "::error::CLANG_VERSION is missing or invalid in ${build_constants}"
    exit 1
fi

versions=()
for clang_package in "${clang_dir}"/clang-r*; 
  do
    if [[ ! -d "${clang_package}" ]];
      then continue
    fi

    version="${clang_package##*/clang-}"
    if [[ "${version}" =~ ^r[0-9]+[a-z]?$ ]];
      then versions+=("${version}")
    fi
done

if [[ ${#versions[@]} -eq 0 ]];
  then
    echo "::error::No versioned clang prebuilts were found"
    exit 1
fi

build_version_available=false
for version in "${versions[@]}"; 
  do
    if [[ "${version}" = "${build_version}" ]];
      then
        build_version_available=true
        break
    fi
done

if [[ "${build_version_available}" != true ]];
  then
    echo "::error::Selected clang branch does not contain CLANG_VERSION ${build_version}" 
    echo "::error::Available versions: ${versions[*]}"
    exit 1
fi

for version in "${versions[@]}"; 
  do
    build_file="${clang_dir}/clang-${version}/BUILD.bazel"

    if [[ ! -f "${build_file}" ]];
      then
        echo "::error::${build_file} is missing"
        exit 1
    fi
    if ! grep -Eq 'name[[:space:]]*=[[:space:]]*"binaries"' "${build_file}";
      then
        echo "::error::${build_file} does not define the legacy binaries target"
        exit 1
    fi
    if ! grep -Eq 'name[[:space:]]*=[[:space:]]*"includes"' "${build_file}";
      then
        echo "::error::${build_file} does not define the legacy includes target"
        exit 1
    fi
    if ! grep -Eq 'name[[:space:]]*=[[:space:]]*"glibc_includes"' "${build_file}";
      then
        echo "::error::${build_file} does not define glibc_includes"
        exit 1
    fi
    if [[ ! -e "${clang_dir}/clang-${version}/bin/llvm-strings" ]];
      then
        echo "::error::${clang_dir}/clang-${version}/bin/llvm-strings is missing"
        exit 1
    fi

    sed -i -E \
      '/^alias\(/,/^\)/ { /name[[:space:]]*=[[:space:]]*"includes"/,/^\)/ s/actual[[:space:]]*=[[:space:]]*":glibc_binaries"/actual = ":glibc_includes"/; }' \
      "${build_file}"

    if ! grep -Fq '"bin/llvm-strings",' "${build_file}";
      then
        if ! grep -Fq '"bin/llvm-readelf",' "${build_file}";
          then
            echo "::error::${build_file} does not define the llvm-strings export list"
            exit 1
        fi

        sed -i '/"bin\/llvm-readelf",/a\    "bin/llvm-strings",' "${build_file}"
    fi
done

versions_file="${kleaf_dir}/versions.bzl"

printf 'VERSIONS = [\n' > "${versions_file}"
for version in "${versions[@]}"; 
  do printf '    "%s",\n' "${version}" >> "${versions_file}"
done

printf ']\n' >> "${versions_file}"
exit 0
