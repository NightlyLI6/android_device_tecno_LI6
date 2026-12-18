#!/bin/bash

_li6_G=$'\033[32m'
_li6_R=$'\033[31m'
_li6_C=$'\033[36m'
_li6_N=$'\033[0m'
_li6_PATCHES="$PWD/device/tecno/LI6/patches"
_li6_started=

_li6_step() {
  if [ -n "$_li6_started" ]; then echo; fi
  _li6_started=1
  printf '%s\n' "${_li6_C}- $1${_li6_N}"
}
_li6_ok()  { printf '%s\n' "${_li6_G}$1${_li6_N}"; }
_li6_err() { printf '%s\n' "${_li6_R}$1${_li6_N}"; }

# $1 = title, $2 = repo dir, $3 = patch file
_li6_git_patch() {
  _li6_step "$1"
  (
    cd "$2" || exit 1
    if git apply --reverse --check "$3" >/dev/null 2>&1; then
      _li6_ok "OK: Already patched"
    elif git apply --check "$3" >/dev/null 2>&1; then
      git apply "$3" && _li6_ok "OK: Patch applied"
    else
      _li6_err "ERROR: Patch is not applied! Maybe you'll have to adapt it to this specific rom source?"
      _li6_err "NOTE: On a tree that was already patched, this can be a false error if a later patch changed the same lines."
    fi
  )
}

_li6_step "Applying Aperture MediaTek HFPS Mode Patch"
(
  cd packages/apps/Aperture || exit 1
  if git log --oneline -1 | grep -q "HFPS Mode"; then
    _li6_ok "OK: Already patched"
  else
    curl -s https://github.com/Nothing-2A/android_packages_apps_Aperture/commit/9509277efc852ad8bdcce204e0d9cfe104b6d190.patch | git am && _li6_ok "OK: Patch applied" || {
      git am --abort >/dev/null 2>&1
      _li6_err "ERROR: Patch is not applied! Maybe you'll have to adapt it to this specific rom source?"
    }
  fi
)

_li6_git_patch "Applying SystemUI shade header insets patch" frameworks/base "$_li6_PATCHES/0001-SystemUI-shade-extra-insets-for-half-open-header.patch"
_li6_git_patch "Applying lights max brightness limit patch" hardware/millennium "$_li6_PATCHES/0002-Lights-limit-max-brightness-to-2031.patch"
_li6_git_patch "Applying SystemUI date visible in QQS patch" frameworks/base "$_li6_PATCHES/0003-SystemUI-date-visible-in-qqs.patch"
_li6_git_patch "Applying SystemUI shade header density scaling fix" frameworks/base "$_li6_PATCHES/0004-SystemUI-shade-header-fix-density-scaling.patch"
_li6_git_patch "Applying SystemUI keep shade clock padding patch" frameworks/base "$_li6_PATCHES/0005-SystemUI-keep-shade-clock-padding-on-density-change.patch"
_li6_git_patch "Applying SystemUI align shade and status bar clock padding patch" frameworks/base "$_li6_PATCHES/0006-SystemUI-align-shade-and-status-bar-clock-padding.patch"
_li6_git_patch "Applying SystemUI remove extra keyguard status icon gap patch" frameworks/base "$_li6_PATCHES/0007-SystemUI-remove-extra-keyguard-status-icon-gap.patch"
_li6_git_patch "Applying telephony apply UICC apps enablement on RIL ack patch" frameworks/opt/telephony "$_li6_PATCHES/0008-Telephony-apply-UICC-apps-enablement-on-RIL-ack.patch"
_li6_git_patch "Applying MediaTek WiFi HAL Soong select true key quoting patch" hardware/mediatek "$_li6_PATCHES/0009-MediaTek-wifi-quote-soong-select-true-keys.patch"
_li6_git_patch "Applying Dolby tooltip position provider patch" vendor/sony/dolby "$_li6_PATCHES/0010-Dolby-tooltip-position-provider-API.patch"
_li6_git_patch "Applying Dolby drop 32-bit proprietary libs patch" vendor/sony/dolby "$_li6_PATCHES/0011-Dolby-drop-32bit-proprietary-libs.patch"

unset -f _li6_step _li6_ok _li6_err _li6_git_patch
unset _li6_G _li6_R _li6_C _li6_N _li6_PATCHES _li6_started
