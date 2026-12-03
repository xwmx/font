#!/usr/bin/env bats

load test_helper

# `list` ######################################################################

@test "'list --source' lists fonts with recorded sources." {
  {
    mkdir -p "${FONT_MANIFEST_DIR}/url" "${FONT_MANIFEST_DIR}/google"
    printf "%s\\n" "${FONT_DIR}/Example.ttf"    > "${FONT_MANIFEST_DIR}/url/Example"
    printf "%s\\n" "${FONT_DIR}/Open Sans.ttf"  > "${FONT_MANIFEST_DIR}/google/Open Sans"
  }

  run "${_FONT}" list --source

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                             ]]
  [[ "${output}" == *"Installed with font:"*      ]]
  [[ "${output}" == *"url Example"*               ]]
  [[ "${output}" == *"google Open Sans"*          ]]
  [[ "${output}" != *"Installed on the system:"*  ]]
}

@test "'list --source' with a source filters installed fonts." {
  {
    mkdir -p "${FONT_MANIFEST_DIR}/url" "${FONT_MANIFEST_DIR}/google"
    printf "%s\\n" "${FONT_DIR}/Example.ttf"    > "${FONT_MANIFEST_DIR}/url/Example"
    printf "%s\\n" "${FONT_DIR}/Open Sans.ttf"  > "${FONT_MANIFEST_DIR}/google/Open Sans"
  }

  run "${_FONT}" list --source google

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                             ]]
  [[ "${output}" == *"google Open Sans"*          ]]
  [[ "${output}" != *"url Example"*               ]]
  [[ "${output}" != *"Installed on the system:"*  ]]
}

@test "'list' searches installed fonts without case sensitivity." {
  {
    mkdir -p "${FONT_MANIFEST_DIR}/google"
    printf "%s\\n" "${FONT_DIR}/Open Sans.ttf" > "${FONT_MANIFEST_DIR}/google/Open Sans"
  }

  run "${_FONT}" list oPeN

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                     ]]
  [[ "${output}" == *"google Open Sans"*  ]]
}

@test "'list' with no matching search results prints a message." {
  run "${_FONT}" list FontListNoMatch

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                 ]]
  [[ "${output}" == *"(no matches)"*  ]]
}

@test "'list --no-source' excludes fonts with recorded sources." {
  {
    mkdir -p "${FONT_DIR}" "${FONT_MANIFEST_DIR}/url"
    _font_file="${FONT_DIR}/FontListTrackedUnique.ttf"
    printf "font data\\n"          > "${_font_file}"
    printf "%s\\n" "${_font_file}" > "${FONT_MANIFEST_DIR}/url/FontListTrackedUnique"
  }

  run "${_FONT}" list --no-source FontListTrackedUnique

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                               ]]
  [[ "${output}" == *"Without a recorded source:"*  ]]
  [[ "${output}" == *"(no matches)"*                ]]
  [[ "${output}" != *"FontListTrackedUnique.ttf"*   ]]
}

@test "'list' with an unsupported source exits with error." {
  run "${_FONT}" list --source unsupported

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                                         ]]
  [[ "${output}" == *"Unsupported font source: unsupported"*  ]]
}

@test "'list' with conflicting source options exits with error." {
  run "${_FONT}" list --source --no-source

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                                           ]]
  [[ "${output}" == *"Can't combine --source and --no-source."* ]]
}
