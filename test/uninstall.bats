#!/usr/bin/env bats

load test_helper

# `uninstall` #################################################################

@test "'uninstall' with an installed file URL removes the font and manifest." {
  {
    declare _font_file="${_TMP_DIR}/Example.ttf"

    printf "font data\\n" > "${_font_file}"

    "${_FONT}" install "file://${_font_file}"
  }

  run "${_FONT}" uninstall "file://${_font_file}"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                               ]]
  [[ "${output}" == *"Removed 1 font file(s) for 'Example' (url)"*  ]]
  [[ ! -e "${FONT_DIR}/Example.ttf"                                 ]]
  [[ ! -e "${FONT_MANIFEST_DIR}/url/Example"                        ]]
}

@test "'uninstall --url' with an installed file URL removes the font and manifest." {
  {
    declare _font_file="${_TMP_DIR}/Example.otf"

    printf "font data\\n" > "${_font_file}"

    "${_FONT}" install "file://${_font_file}"
  }

  run "${_FONT}" uninstall --url "file://${_font_file}"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                               ]]
  [[ "${output}" == *"Removed 1 font file(s) for 'Example' (url)"*  ]]
  [[ ! -e "${FONT_DIR}/Example.otf"                                 ]]
  [[ ! -e "${FONT_MANIFEST_DIR}/url/Example"                        ]]
}

@test "'uninstall' with an unrecognized file URL exits with error." {
  run "${_FONT}" uninstall "file://"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                       ]]
  [[ "${output}" =~ Unrecognized\ font\ URL ]]
}

@test "'uninstall' with a missing install record exits with error." {
  run "${_FONT}" uninstall "file://${_TMP_DIR}/Missing.ttf"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                   ]]
  [[ "${output}" =~ No\ manifest\ found ]]
}

@test "'uninstall --url' with a source argument exits with error." {
  run "${_FONT}" uninstall --url "https://example.com/Example.ttf" --source google

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                                                   ]]
  [[ "${output}" == *"A URL can't be combined with a source or font."*  ]]
}

@test "'uninstall' with no arguments exits with error and prints usage." {
  run "${_FONT}" uninstall

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}"    == 1                ]]
  [[ "${lines[0]}"  =~ Usage:           ]]
  [[ "${lines[1]}"  =~ font\ uninstall  ]]
}
