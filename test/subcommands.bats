#!/usr/bin/env bats

load test_helper

# `subcommands` ###############################################################

@test "'subcommands' lists the same entries with and without formatting." {
  run "${_FONT}" subcommands --raw

  _raw_output="${output}"
  _raw_status="${status}"

  run "${_FONT}" subcommands

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${_raw_status}"         == 0                          ]]
  [[ "${status}"              == 0                          ]]
  [[ "${output}"              == *"Available subcommands:"* ]]
  _formatted_entries="$(printf "%s\n" "${output}" | sed -n 's/^  //p')"
  [[ "${_formatted_entries}"  == "${_raw_output}"           ]]
}

@test "'subcommands --raw' lists entries in sorted order." {
  run "${_FONT}" subcommands --raw

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                     ]]
  [[ "${output}" == "$(printf "%s\n" "${output}" | sort)" ]]
}
