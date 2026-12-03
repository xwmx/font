#!/usr/bin/env bats

load test_helper

# `search` ####################################################################

_mock_search_catalogs() {
  mkdir -p "${_TMP_DIR}/bin"
  cat > "${_TMP_DIR}/bin/curl" <<'HEREDOC'
#!/usr/bin/env bash

_output=
_url=
while (($#))
do
  case "${1}" in
    -o)
      _output="${2}"
      shift 2
      ;;
    *)
      _url="${1}"
      shift
      ;;
  esac
done

case "${_url}" in
  https://formulae.brew.sh/cask-font/)
    printf '%s\n' \
      '<tr><td><a href="/cask/font-example">font-example</a></td><td>Example Brew Font</td></tr>' \
      > "${_output}"
    ;;
  https://api.fontshare.com/v2/fonts?*)
    printf '%s\n' \
      '{"fonts":[{"name":"Example Fontshare Font","slug":"example-fontshare"}]}' \
      > "${_output}"
    ;;
  https://fonts.google.com/metadata/fonts)
    printf '%s\n' \
      ")]}'" \
      '{"familyMetadataList":[{"family":"Example Google Font"}]}' \
      > "${_output}"
    ;;
  *)
    exit 1
    ;;
esac
HEREDOC
  chmod +x "${_TMP_DIR}/bin/curl"
  export PATH="${_TMP_DIR}/bin:${PATH}"
}

@test "'search' lists matching fonts from all catalogs." {
  {
    _mock_search_catalogs
  }

  run "${_FONT}" search example

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                             ]]
  [[ "${output}" == *"Example Brew Font"*                         ]]
  [[ "${output}" == *"font install homebrew font-example"*        ]]
  [[ "${output}" == *"Example Fontshare Font"*                    ]]
  [[ "${output}" == *"font install fontshare example-fontshare"*  ]]
  [[ "${output}" == *"Example Google Font"*                       ]]
  [[ "${output}" == *"font install google"*                       ]]
  [[ "${output}" == *"3 match(es)"*                               ]]
}

@test "'search' with no matches reports no matches for each catalog." {
  {
    _mock_search_catalogs
  }

  run "${_FONT}" search FontSearchNoMatchUnique

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                             ]]
  [[ "${output}" == *"Homebrew:"*"(no matches)"*  ]]
  [[ "${output}" == *"Fontshare:"*"(no matches)"* ]]
  [[ "${output}" == *"Google:"*"(no matches)"*    ]]
  [[ "${output}" == *"0 match(es)"*               ]]
}

@test "'search' with an invalid pattern exits with error." {
  run "${_FONT}" search "["

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                             ]]
  [[ "${output}" == *"Invalid search pattern: ["* ]]
}

@test "'search' with no arguments exits with error and prints usage." {
  run "${_FONT}" search

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}"    == 1            ]]
  [[ "${lines[0]}"  =~ Usage:       ]]
  [[ "${lines[1]}"  =~ font\ search ]]
}
