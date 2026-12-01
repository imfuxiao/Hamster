#!/usr/bin/env bash
# encoding: utf-8
set -e

# 输入方案构建脚本
#
# 默认模式（MIT 合规构建）：
#   仅将仓输入法自带的 hamster.yaml 打包至 Resources/SharedSupport/SharedSupport.zip，
#   不内置任何 GPL/LGPL 许可的第三方输入方案（用户可在应用内自行导入所需 Rime 方案）。
#
# 可选环境变量：
#   INCLUDE_OPENCC=1            附带 OpenCC 简繁转换数据（Apache-2.0 许可）
#   INCLUDE_COPYLEFT_SCHEMAS=1  额外拉取并打包 rime-prelude / rime-essay / rime-emoji（LGPL-3.0）
#                               及 rime-ice（GPL-3.0-or-later）。启用此选项时，请自行履行对应
#                               GPL/LGPL 许可证义务，勿将产物仅按 MIT 分发。

if [[ -z "${CI_PRIMARY_REPOSITORY_PATH}" ]]; then
  CI_PRIMARY_REPOSITORY_PATH="$PWD"
  WORK="$(pwd)"
else
  WORK="${CI_PRIMARY_REPOSITORY_PATH}"
fi

INCLUDE_OPENCC="${INCLUDE_OPENCC:-0}"
INCLUDE_COPYLEFT_SCHEMAS="${INCLUDE_COPYLEFT_SCHEMAS:-0}"

OUTPUT="${CI_PRIMARY_REPOSITORY_PATH}/.tmp"
DST_PATH="${OUTPUT}/SharedSupport"
rm -rf .plum "${OUTPUT}"
mkdir -p "${DST_PATH}"

if [[ "${INCLUDE_OPENCC}" == "1" || "${INCLUDE_COPYLEFT_SCHEMAS}" == "1" ]]; then
  # 下载已编译过的 librime 及 OpenCC 数据（BSD-3-Clause / Apache-2.0）
  rime_version=1.8.5
  rime_git_hash=08dd95f
  if [[ ! -d .deps ]]; then
    rime_archive="rime-${rime_git_hash}-macOS.tar.bz2"
    rime_download_url="https://github.com/rime/librime/releases/download/${rime_version}/${rime_archive}"

    rime_deps_archive="rime-deps-${rime_git_hash}-macOS.tar.bz2"
    rime_deps_download_url="https://github.com/rime/librime/releases/download/${rime_version}/${rime_deps_archive}"

    rm -rf .deps && mkdir -p .deps && (
      cd .deps
      [ -z "${no_download}" ] && curl -LO "${rime_download_url}"
      tar --bzip2 -xf "${rime_archive}"
      [ -z "${no_download}" ] && curl -LO "${rime_deps_download_url}"
      tar --bzip2 -xf "${rime_deps_archive}"
    )
  fi

  mkdir -p "${DST_PATH}/opencc"
  cp -r .deps/share/opencc "${DST_PATH}"
fi

if [[ "${INCLUDE_COPYLEFT_SCHEMAS}" == "1" ]]; then
  echo "WARNING: INCLUDE_COPYLEFT_SCHEMAS=1 enabled."
  echo "WARNING: Bundling LGPL-3.0 (rime-prelude/rime-essay/rime-emoji) and GPL-3.0 (rime-ice) schemas."

  git clone --depth 1 https://github.com/rime/plum.git "${OUTPUT}/.plum"

  for package in prelude rime-essay; do
    bash "${OUTPUT}/.plum/scripts/install-packages.sh" "${package}" "${DST_PATH}"
  done

  # 绘文字（LGPL-3.0）
  # 方案来源: https://github.com/rime/rime-emoji
  rime_emoji_version="15.0"
  rime_emoji_archive="rime-emoji-${rime_emoji_version}.zip"
  rime_emoji_download_url="https://github.com/rime/rime-emoji/archive/refs/tags/${rime_emoji_version}.zip"
  rm -rf "${OUTPUT}/.emoji" && mkdir -p "${OUTPUT}/.emoji" && (
    cd "${OUTPUT}/.emoji"
    [ -z "${no_download}" ] && curl -Lo "${rime_emoji_archive}" "${rime_emoji_download_url}"
    unzip "${rime_emoji_archive}" -d .
    rm -rf "${rime_emoji_archive}"
    cd "rime-emoji-${rime_emoji_version}"
    for target in category word; do
      "${WORK}/.deps/bin/opencc" -c "${WORK}/.deps/share/opencc/t2s.json" -i "opencc/emoji_${target}.txt" > "${target}.txt"
      # workaround for rime/rime-emoji#48
      # macOS sed 和 GNU sed 不同，见 https://stackoverflow.com/a/4247319/6676742
      sed -i'.original' -e 's/鼔/鼓/g' "${target}.txt"
      cat "${target}.txt" "opencc/emoji_${target}.txt" | awk '!seen[$1]++' > "../emoji_${target}.txt"
    done
  ) && \
  cp "${OUTPUT}/.emoji/"emoji_*.txt "${DST_PATH}/opencc/" && \
  cp "${OUTPUT}/.emoji/rime-emoji-${rime_emoji_version}/opencc/emoji.json" "${DST_PATH}/opencc/"

  # 整理 DST_PATH 输入方案文件, 生成最终版本 default.yaml
  pushd "${DST_PATH}" > /dev/null
  echo '' > schema_list.yaml
  sed '{
    s/^config_version: \(["]*\)\([0-9.]*\)\(["]*\)$/config_version: \1\2.minimal\3/
    /- schema:/d
    /^schema_list:$/r schema_list.yaml
  }' default.yaml > default.yaml.min
  rm schema_list.yaml
  mv default.yaml.min default.yaml
  popd > /dev/null
fi

# 生成 SharedSupport.zip（至少包含 hamster.yaml）
mkdir -p "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport"
(
  cp "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/hamster.yaml" "${DST_PATH}"
  cd "${DST_PATH}"
  zip -r SharedSupport.zip ./*
) && cp "${DST_PATH}/SharedSupport.zip" "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/"

if [[ "${INCLUDE_COPYLEFT_SCHEMAS}" == "1" ]]; then
  # 可选内置方案：雾凇拼音（GPL-3.0-or-later）
  input_scheme_name=rime-ice

  rm -rf "${OUTPUT}/.${input_scheme_name}" && \
    git clone --depth 1 "https://github.com/iDvel/${input_scheme_name}" "${OUTPUT}/.${input_scheme_name}" && (
      cd "${OUTPUT}/.${input_scheme_name}"
      zip -r "${input_scheme_name}.zip" ./*
    ) && \
    cp -R "${OUTPUT}/.${input_scheme_name}/"*.zip "${CI_PRIMARY_REPOSITORY_PATH}/Resources/SharedSupport/"
fi
