#!/usr/bin/env bats

load test_helper

# `help` ######################################################################

@test "'help' displays the program overview and available subcommands." {
  run "${_FONT}" help

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                       ]]
  [[ "${output}" == *"Manage fonts via the command line."*  ]]
  [[ "${output}" == *"Usage:"*                              ]]
  [[ "${output}" == *"Available subcommands:"*              ]]
  [[ "${output}" == *"  install"*                           ]]
  [[ "${output}" == *"  uninstall"*                         ]]
}

@test "'help' with a subcommand displays its usage and description." {
  run "${_FONT}" help install

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                   ]]
  [[ "${output}" == *"Usage:"*                          ]]
  [[ "${output}" == *"font install <source> <font>"*    ]]
  [[ "${output}" == *"Description:"*                    ]]
  [[ "${output}" == *"Install a <font> from <source>"*  ]]
}

@test "'help' with an unknown subcommand displays a fallback message." {
  run "${_FONT}" help unknown

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}" == 0                                           ]]
  [[ "${output}" == "No additional information for \`unknown\`" ]]
}
