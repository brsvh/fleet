{
  config,
  lib,
  ...
}:
let
  inherit (lib)
    concatLists
    elem
    filter
    filterAttrs
    foldl'
    mapAttrs
    mapAttrsToList
    removePrefix
    splitString
    unique
    ;

  allHosts = [
    "azaleoid"
    "erythron"
    "magnolia"
  ];

  commonIgnorePatterns = [
    "(?d).#*"
    "(?d)#*#"
    "(?d)*~"
    "(?d).~lock.*#"
    "(?d)*.swp"
    "(?d)*.swo"
  ];

  deviceIds = {
    azaleoid = "GKC22MB-DFUYI7B-QZLCC7A-B4YXY5Z-SLECWO2-2RW6GDE-BS3ESIQ-5FI4EAR";
    erythron = "L5AVNZ7-TELT3WP-MQHIXVP-SESD5C5-JYPL4UF-SK77W76-NYCMTAC-VBIKKQJ";
    magnolia = "AVFPRK4-RCCA5LC-DGCLC4E-EWYEGHU-I7VCFZV-WDNMBLQ-VP7KNDT-YG27SQU";
  };

  folderSpecs = {
    org = {
      extraIgnorePatterns = [
        "/calendar.org"
        "/.id-locations"
      ];

      path = "${homeDir}/doc/org";
    };
  };

  homeDir = "/home/bingshan";
  hostName = config.networking.hostName;
  hubHost = "magnolia";
  stateDir = "${homeDir}/.local/state/syncthing";
  versionsDir = "${stateDir}/versions";

  # Include the local device so overrideDevices does not attempt to delete it.
  activeDeviceNames =
    if hostName == hubHost then
      allHosts
    else
      [
        hostName
        hubHost
      ];

  devices =
    mapAttrs
      (
        name: id:
        if name == hostName then
          {
            inherit
              id
              ;
          }
        else
          {
            inherit
              id
              ;

            addresses = [
              "tcp://${name}.tail.bingshan.org:22000"
            ];
          }
      )
      (
        filterAttrs (
          name: _: elem name activeDeviceNames
        ) deviceIds
      );

  hostFolderSpecs = filterAttrs (
    _: spec: elem hostName (spec.hosts or allHosts)
  ) folderSpecs;

  folders = mapAttrs (
    id: spec:
    let
      hosts = spec.hosts or allHosts;
    in
    {
      inherit (spec)
        path
        ;

      devices =
        if hostName == hubHost then
          filter (host: host != hubHost) hosts
        else
          [
            hubHost
          ];

      fsWatcherDelayS = 10;
      fsWatcherEnabled = true;

      ignorePatterns =
        commonIgnorePatterns
        ++ (spec.extraIgnorePatterns or [ ]);

      maxConflicts = -1;
      rescanIntervalS = 14400;

      versioning = {
        fsPath = "${versionsDir}/${id}";

        params = {
          cleanInterval = "3600";
          maxAge = "2592000";
        };

        type = "staggered";
      };
    }
  ) hostFolderSpecs;

  expandHomePrefixes =
    path:
    let
      parts = splitString "/" (
        removePrefix "${homeDir}/" path
      );
    in
    (foldl'
      (
        acc: part:
        let
          next = "${acc.current}/${part}";
        in
        {
          current = next;
          dirs = acc.dirs ++ [ next ];
        }
      )
      {
        current = homeDir;
        dirs = [ ];
      }
      parts
    ).dirs;

  folderDirectories = unique (
    concatLists (
      mapAttrsToList (
        _: spec: expandHomePrefixes spec.path
      ) hostFolderSpecs
    )
  );
in
{
  services = {
    syncthing = {
      configDir = "${homeDir}/.config/syncthing";
      dataDir = stateDir;
      databaseDir = stateDir;
      group = "users";

      settings = {
        inherit
          devices
          folders
          ;
      };

      user = "bingshan";
    };
  };

  systemd = {
    tmpfiles = {
      rules = [
        "d ${stateDir} 0700 bingshan users -"
        "d ${versionsDir} 0700 bingshan users -"
      ]
      ++ map (
        dir: "d ${dir} 0755 bingshan users -"
      ) folderDirectories;
    };
  };
}
