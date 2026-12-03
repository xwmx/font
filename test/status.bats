#!/usr/bin/env bats

load test_helper

# `status` ####################################################################

@test "'status' with an installed font reports all files present." {
  {
    mkdir -p "${FONT_DIR}" "${FONT_MANIFEST_DIR}/url"

    declare _font_file="${FONT_DIR}/Example.ttf"

    printf "font data\\n" > "${_font_file}"
    printf "%s\\n" "${_font_file}" > "${FONT_MANIFEST_DIR}/url/Example"
  }

  run "${_FONT}" status url Example

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                                     ]]
  [[ "${output}" == *"Installed: 'Example' (url) [1/1 file(s) present]"*  ]]
}

@test "'status' with a missing manifest reports not installed." {
  run "${_FONT}" status url Missing

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                                   ]]
  [[ "${output}" == *"Not installed: 'Missing' (url)"*  ]]
}

@test "'status' with a missing installed file reports incomplete." {
  {
    mkdir -p "${FONT_MANIFEST_DIR}/url"

    printf "%s\\n" "${FONT_DIR}/Missing.ttf" > "${FONT_MANIFEST_DIR}/url/Example"
  }

  run "${_FONT}" status url Example

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                                                                 ]]
  [[ "${output}" == *"Incomplete or missing: 'Example' (url) [0/1 file(s) present]"*  ]]
}

@test "'status --url' with an installed file URL reports installed." {
  {
    declare _font_file="${_TMP_DIR}/Example.otf"

    printf "font data\\n" > "${_font_file}"

    "${_FONT}" install "file://${_font_file}"
  }

  run "${_FONT}" status --url "file://${_font_file}"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                                     ]]
  [[ "${output}" == *"Installed: 'Example' (url) [1/1 file(s) present]"*  ]]
}

@test "'status --url' with a source argument exits with error." {
  run "${_FONT}" status --url "https://example.com/Example.ttf" --source google

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                                                   ]]
  [[ "${output}" == *"A URL can't be combined with a source or font."*  ]]
}

@test "'status' with no arguments exits with error and prints usage." {
  run "${_FONT}" status

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}"    == 1            ]]
  [[ "${lines[0]}"  =~ Usage:       ]]
  [[ "${lines[1]}"  =~ font\ status ]]
}
