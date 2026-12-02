#!/usr/bin/env bash
# encoding: utf-8
set -e

# 输入方案构建脚本（无 GPL/LGPL 依赖）：
# 1. 从 librime 依赖包提取 OpenCC 简繁转换词典（Apache-2.0）
# 2. 拉取独立编写的基础共享配置 rime-base-shared-support（MIT）
# 3. 连同 hamster.yaml 一起打包生成 Resources/SharedSupport/SharedSupport.zip
# 4. 下载预置方案包 wanxiang-mini.zip（CC BY 4.0）至 Resources/SharedSupport/

if [[ -z "${CI_PRIMARY_REPOSITORY_PATH}" ]]; then
  CI_PRIMARY_REPOSITORY_PATH="$PWD"
fi

# 下文 .deps 等相对路径都以仓库根目录为基准。
cd "${CI_PRIMARY_REPOSITORY_PATH}"

# 下载 librime 依赖包（仅用于提取 share/opencc 词典）
rime_version=1.18.0
rime_deps_archive="rime-deps-${rime_version}-macOS-universal.tar.bz2"
rime_deps_download_url="https://github.com/rime/librime/releases/download/${rime_version}/${rime_deps_archive}"

if [ -z "${no_download}" ]; then
  rm -rf .deps && mkdir -p .deps && (
    cd .deps
    curl -fL --retry 3 -o "${rime_deps_archive}" "${rime_deps_download_url}"
    tar --bzip2 -xf "${rime_deps_archive}"
  )
else
  mkdir -p .deps
  if [ ! -d ".deps/share/opencc" ]; then
    if [ ! -f ".deps/${rime_deps_archive}" ]; then
      echo "no_download is set, but .deps/share/opencc and .deps/${rime_deps_archive} do not exist." >&2
      exit 1
    fi
    (
      cd .deps
      tar --bzip2 -xf "${rime_deps_archive}"
    )
  fi
fi

OUTPUT="${CI_PRIMARY_REPOSITORY_PATH}/.tmp"
DST_PATH="${OUTPUT}/SharedSupport"
rm -rf .plum "${OUTPUT}"
mkdir -p "${DST_PATH}/opencc"
cp -r .deps/share/opencc "${DST_PATH}"

# 拉取基础共享配置（default.yaml / key_bindings.yaml / punctuation.yaml / symbols.yaml）
shared_support_cache_dir=".deps/rime-base-shared-support"
if [ -z "${no_download}" ]; then
  rm -rf "${shared_support_cache_dir}"
  git clone --depth 1 https://github.com/imfuxiao/rime-base-shared-support.git "${shared_support_cache_dir}"
elif [ ! -d "${shared_support_cache_dir}" ]; then
  echo "no_download is set, but ${shared_support_cache_dir} does not exist." >&2
  exit 1
fi
cp "${shared_support_cache_dir}"/*.yaml "${DST_PATH}/"

# 生成 SharedSupport.zip（包含 opencc、基础共享配置与 hamster.yaml）
mkdir -p "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport"
(
  cp "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/hamster.yaml" "${DST_PATH}"
  cd "${DST_PATH}/"
  zip -r SharedSupport.zip ./*
) && cp "${DST_PATH}/SharedSupport.zip" "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/"

# 内置方案：从 Release 直接下载预置方案包 wanxiang-mini（CC BY 4.0）
input_scheme_name=wanxiang-mini
input_scheme_release_url="https://github.com/imfuxiao/${input_scheme_name}/releases/latest/download/${input_scheme_name}.zip"
input_scheme_cache_zip=".deps/${input_scheme_name}.zip"

if [ -z "${no_download}" ]; then
  rm -f "${input_scheme_cache_zip}"
  curl -fL --retry 3 -o "${input_scheme_cache_zip}" "${input_scheme_release_url}"
elif [ ! -f "${input_scheme_cache_zip}" ]; then
  echo "no_download is set, but ${input_scheme_cache_zip} does not exist." >&2
  exit 1
fi
cp "${input_scheme_cache_zip}" "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/${input_scheme_name}.zip"

echo "Input schema build completed."
ls -la "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/"
