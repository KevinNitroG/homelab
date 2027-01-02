locals {
  home_allowlist = {
    "1377x.to"                      = true,
    "ads-cdn.fptplay.net"           = true,
    "akamaized.net"                 = true,
    "anonyviet.com"                 = true,
    "api.fptplay.net"               = true,
    "api.vip.miui.com"              = true,
    "apkmoddone.com"                = true,
    "app-measurement.com"           = true,
    "app.adjust.com"                = true,
    "app.appsflyer.com"             = true,
    "beacons.gvt2.com"              = true,
    "c.office.com"                  = true,
    "calemtv.000webhostapp.com"     = true,
    "captive.apple.com"             = true,
    "cdn.fbsbx.com"                 = true,
    "click.discord.com"             = true,
    "click.redditmail.com"          = true,
    "cloudflare.com"                = true,
    "doubleclick.net"               = true,
    "fptplay.vn"                    = true,
    "gecko-sg.byteoversea.com"      = true,
    "genzacademy.vn"                = true,
    "googleadservice.net"           = true,
    "googleapis.com"                = true,
    "googletagmanager.com"          = true,
    "gvt1.com"                      = true,
    "hdflix.app"                    = true,
    "hoctapgiare.epizy.com"         = true,
    "imasdk.googleapis.com"         = true,
    "ipacrack.com"                  = true,
    "js.datadome.co"                = true,
    "js.monitor.azure.com"          = true,
    "koyeb.app"                     = true,
    "lambassvn.github.io"           = true,
    "langkhach89.workers.dev"       = true,
    "magiskmanager.com"             = true,
    "messenger.com"                 = true,
    "microsoft.com"                 = true,
    "msn.com"                       = true,
    "octopus-stream01-cads.fpt.vn"  = true,
    "officeapps.live.com"           = true,
    "oneclient.sfx.ms"              = true,
    "pagead2.googlesyndication.com" = true,
    "play.google.com"               = true,
    "play.googleapis.com"           = true,
    "popads.net"                    = true,
    "qanda.ai"                      = true,
    "returnyoutubedislikeapi.com"   = true,
    "s.youtube.com"                 = true,
    "sentry.d.xiaomi.net"           = true,
    "sponsor.ajay.app"              = true,
    "ssl.google-analytics.com"      = true,
    "static.fptplay.net"            = true,
    "taiphanmempc.net"              = true,
    "tracking.miui.com"             = true,
    "ua.fptplay.net"                = true,
    "uit.edu.vn"                    = true,
    "viotp.com"                     = true,
    "vnuhcm.edu.vn"                 = true,
    "web.vip.miui.com"              = true,
    "wifi-api.adsplay.net"          = true,
    "wificp.fpt.vn"                 = true,
    "www.rockmods.net"              = true,
    "xtracloud.net"                 = true,
    "zaloapp.com"                   = true,
    "zapps.vn"                      = true,
  }

  home_denylist = {
    "cdn.polyfill.io"      = true
    "polyfill.io"          = true
    "connect.facebook.com" = false
    "connect.facebook.net" = false
  }
}

resource "nextdns_profile" "home" {
  name = "Main Home"
  lifecycle {
    prevent_destroy = true
  }
}

resource "nextdns_security" "home" {
  profile_id = nextdns_profile.home.id

  ai_threat_detection        = false
  cryptojacking              = true
  csam                       = false
  data_drop_services         = false
  ddns                       = false
  decentralized_web_gateways = false
  dga                        = false
  dns_payload_delivery       = false
  dns_rebinding              = false
  free_hosting_domains       = false
  google_safe_browsing       = false
  high_risk_tlds             = false
  idn_homographs             = false
  newly_active_domains       = false
  nrd                        = false
  parking                    = true
  residential_hosting        = false
  threat_intelligence_feeds  = false
  tlds                       = []
  tunneling_endpoints        = false
  typosquatting              = false
  untrusted_certificates     = false
}

resource "nextdns_privacy" "home" {
  profile_id         = nextdns_profile.home.id
  allow_affiliate    = true
  disguised_trackers = true
  natives = [
    "apple",
    "windows",
  ]
  blocklists = [
    "adguard-dns-filter",
    "adguard-mobile-ads-filter",
    "hagezi-multi-pro",
    "hostsvn",
    "nextdns-reddit",
    "nextdns-youtube",
  ]
}

resource "nextdns_parental_control" "home" {
  profile_id              = nextdns_profile.home.id
  block_bypass            = false
  categories              = {}
  safe_search             = false
  services                = {}
  youtube_restricted_mode = false
}

resource "nextdns_settings" "home" {
  profile_id              = nextdns_profile.home.id
  anonymized_ecs          = true
  block_page              = true
  bypass_age_verification = true
  cache_boost             = true
  cname_flattening        = false
  logs_client_ips         = true
  logs_domains            = true
  logs_enabled            = true
  logs_location           = "ch"
  logs_retention          = "2 years"
  web3                    = true
}

resource "nextdns_allowlist" "home" {
  profile_id = nextdns_profile.home.id
  dynamic "domain" {
    for_each = local.home_allowlist
    content {
      id     = domain.key
      active = domain.value
    }
  }
}

resource "nextdns_denylist" "home" {
  profile_id = nextdns_profile.home.id
  dynamic "domain" {
    for_each = merge(
      local.home_denylist,
      { for domain in var.revoke_guard_normal_domains : domain => true },
      { for domain in var.revoke_guard_enhanced_domains : domain => true },
    )
    content {
      id     = domain.key
      active = domain.value
    }
  }
}

resource "nextdns_rewrites" "home" {
  profile_id = nextdns_profile.home.id

  dynamic "rewrite" {
    for_each = setunion(
      toset(
        [
          for pair in setproduct(
            [
              "alertmanager",
              "alloy",
              "aria2",
              "authentik",
              "bazarr",
              "dbgate",
              "filebrowser",
              "glance",
              "grafana",
              "holyarrs",
              "jellyfin",
              "kavita",
              "kevblink",
              "kite",
              "metube",
              "openclaw",
              "prometheus",
              "prowlarr",
              "qbittorrent",
              "radarr",
              "rclone",
              "redpanda",
              "rustfs",
              "rustfs-api",
              "seerr",
              "shelfmark",
              "sonarr",
            ],
            [
              "kev",
              "kevinnitro.id.vn",
            ]
          ) : "${pair[0]}.${pair[1]}"
        ]
      ),
      toset(
        [
          "flux-webhook.kevinnitro.id.vn",
          "kubernetes.kevinnitro.id.vn",
          "ssh.kevinnitro.id.vn",
        ]
      ),
    )
    content {
      domain = rewrite.value
      answer = "192.168.28.25"
    }
  }
}
