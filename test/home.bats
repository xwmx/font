#!/usr/bin/env bats

load test_helper

# `home` ######################################################################

_mock_homebrew_casks() {
  mkdir -p "${_TMP_DIR}/bin"
  cat > "${_TMP_DIR}/bin/brew" <<'HEREDOC'
#!/usr/bin/env bash
exit 0
HEREDOC
  chmod +x "${_TMP_DIR}/bin/brew"
  export PATH="${_TMP_DIR}/bin:${PATH}"
}

@test "'home' with no installed fonts reports an empty state." {
  {
    _mock_homebrew_casks
  }

  run "${_FONT}" home

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}"    == 0                                      ]]
  [[ "${lines[0]}"  =~ ^0\ installed\ fonts$                  ]]
  [[ "${lines[1]}"  =~ ^[0-9]+\ system\ fonts$                ]]
  [[ "${output}"    == *"No fonts installed with font yet."*  ]]
  [[ "${output}"    == *"Run 'font help' for all commands."*  ]]
}

@test "'home' lists installed fonts and summarizes entries beyond five." {
  {
    _mock_homebrew_casks

    mkdir -p "${FONT_MANIFEST_DIR}/google"

    for _index in {1..6}
    do
      printf "%s\\n" "${FONT_DIR}/Font${_index}.ttf" \
        > "${FONT_MANIFEST_DIR}/google/Font${_index}"
    done
  }

  run "${_FONT}" home

  printf "\${status}: '%s'\\n" "${status}"
  printf "\${output}: '%s'\\n" "${output}"

  [[ "${status}"    == 0                        ]]
  [[ "${lines[0]}"  == "6 installed fonts"      ]]
  [[ "${lines[1]}"  =~ ^[0-9]+\ system\ fonts$  ]]
  [[ "${output}"    == *"Installed"*            ]]
  [[ "${output}"    == *"google Font1"*         ]]
  [[ "${output}"    == *"google Font5"*         ]]
  [[ "${output}"    == *"… 1 more"*             ]]
  [[ "${output}"    != *"google Font6"*         ]]
}
