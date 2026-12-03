#!/usr/bin/env bats

load test_helper

# `open` ######################################################################

@test "'open --print' with a direct URL prints the URL." {
  run "${_FONT}" open --print "https://example.com/fonts/Example.ttf"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                       ]]
  [[ "${output}" == "https://example.com/fonts/Example.ttf" ]]
}

@test "'open --print --url' prints the URL." {
  run "${_FONT}" open --print --url "https://example.com/fonts/Example.ttf"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                       ]]
  [[ "${output}" == "https://example.com/fonts/Example.ttf" ]]
}

@test "'open --print' with a font download URL prints the font page URL." {
  run "${_FONT}" open --print "https://api.fontshare.com/v2/fonts/download/paquito"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                         ]]
  [[ "${output}" == "https://www.fontshare.com/fonts/paquito" ]]
}

@test "'open --url' with a source argument exits with error." {
  run "${_FONT}" open --url "https://example.com/fonts/Example.ttf" --source google

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                                                   ]]
  [[ "${output}" == *"A URL can't be combined with a source or font."*  ]]
}

@test "'open --url' with an invalid URL exits with error." {
  run "${_FONT}" open --url "not-a-url"

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 1                           ]]
  [[ "${output}" == *"Invalid URL: not-a-url"*  ]]
}

@test "'open' with no arguments exits with error and prints usage." {
  run "${_FONT}" open

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}"    == 1          ]]
  [[ "${lines[0]}"  =~ Usage:     ]]
  [[ "${lines[1]}"  =~ font\ open ]]
}
