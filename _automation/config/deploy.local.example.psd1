@{
    Transport = 'Linux'
    Version = '0409_6_36'
    Linux = @{
        Host = '192.168.254.55'
        User = 'dev'
        WorkPath = 'hw-services/hwupdate-files' # A versão é acrescentada ao caminho.
        OutputPath = 'hw-services/hwupdate'
        ReleaseScript = 'hw-services/release-hwupdate.sh'
    }
}
