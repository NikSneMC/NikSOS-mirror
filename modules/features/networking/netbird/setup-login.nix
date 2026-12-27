{lib}: client: setupKeyFile: {
  unitConfig.ConditionFileNotEmpty = setupKeyFile;
  serviceConfig.TimeoutStartSec = lib.mkDefault "90s";
  script = lib.mkForce ''
    for attempt in {1..10}; do
      if ${lib.getExe client.wrapper} up --setup-key-file "$CREDENTIALS_DIRECTORY/setup-key"; then
        exit 0
      fi
      sleep 3
    done
    exit 1
  '';
}
