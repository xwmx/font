#!/usr/bin/env bats

load test_helper

# `install` ###################################################################

@test "'install' with a valid file URL installs a font." {
  {
    _font_file="${_TMP_DIR}/Example.ttf"
    printf "font data\\n" > "${_font_file}"
  }

  run "${_FONT}" install "file://${_font_file}"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                                           ]]
  [[ "${output}" == *"Installed 1 font file(s) for 'Example'"*                  ]]
  [[ -f "${FONT_DIR}/Example.ttf"                                               ]]
  [[ "$(cat "${FONT_DIR}/Example.ttf")"           == "font data"                ]]
  [[ "$(cat "${FONT_MANIFEST_DIR}/url/Example")"  == "${FONT_DIR}/Example.ttf"  ]]
}

@test "'install --url' with a valid file URL installs a font." {
  {
    _font_file="${_TMP_DIR}/Example.otf"
    printf "font data\\n" > "${_font_file}"
  }

  run "${_FONT}" install --url "file://${_font_file}"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                                         ]]
  [[ "${output}" == *"Installed 1 font file(s) for 'Example'"*                ]]
  [[ -f "${FONT_DIR}/Example.otf"                                             ]]
  [[ "$(cat "${FONT_MANIFEST_DIR}/url/Example")" == "${FONT_DIR}/Example.otf" ]]
}

@test "'install' with an unsupported file URL exits with error." {
  run "${_FONT}" install "file://${_TMP_DIR}/Example.txt"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                 ]]
  [[ "${output}" =~ Unsupported\ URL  ]]
  [[ ! -e "${FONT_DIR}/Example.txt"   ]]
}

@test "'install' with a missing file URL exits with error." {
  run "${_FONT}" install "file://${_TMP_DIR}/Missing.ttf"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                 ]]
  [[ "${output}" =~ File\ not\ found  ]]
  [[ ! -e "${FONT_DIR}/Missing.ttf"   ]]
}

@test "'install --url' with a source argument exits with error." {
  run "${_FONT}" install --url "https://example.com/Example.ttf" --source google

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1 ]]
  [[ "${output}" == *"URL can't be combined with a source or font."* ]]
}

@test "'install' with no arguments exits with error and prints usage." {
  run "${_FONT}" install

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}"    == 1              ]]
  [[ "${lines[0]}"  =~ Usage:         ]]
  [[ "${lines[1]}"  =~ font\ install  ]]
}
