module "cloudflare" {
  source = "./modules/cloudflare"

  account_id = var.cloudflare_account_id
  zone_id    = var.cloudflare_zone_id
  dns_records = {
    github_a_1    = { id = "538fe995d526b5512ab5eb626422d63e", type = "A", content = "185.199.108.153", comment = "Github Page" }
    github_a_2    = { id = "e837e3cd616add29af0b5f123ccaf5ed", type = "A", content = "185.199.109.153", comment = "Github Page 2" }
    github_a_3    = { id = "5296b244317bf3eb0f984e98021f5db9", type = "A", content = "185.199.110.153", comment = "Github Page 3" }
    github_a_4    = { id = "8d1b137d9d11a21605a1be86ad211480", type = "A", content = "185.199.111.153", comment = "Github Page 4" }
    github_aaaa_1 = { id = "90494439c72b059f4005ca7f05faf95d", type = "AAAA", content = "2606:50c0:8000::153", comment = "Github Page 1" }
    github_aaaa_2 = { id = "efe6caf8e56913b36930170637823d85", type = "AAAA", content = "2606:50c0:8001::153", comment = "Github Page 2" }
    github_aaaa_3 = { id = "a32f250f29ffc09a42fb7085a730326b", type = "AAAA", content = "2606:50c0:8002::153", comment = "Github Page 3" }
    github_aaaa_4 = { id = "10260af9210f6caba6a10de5e1ec2c28", type = "AAAA", content = "2606:50c0:8003::153", comment = "Github Page 4" }
    google_verification = {
      id      = "d41530b528fe41843d837f6a5da56eac"
      type    = "TXT"
      content = "\"google-site-verification=MQW8kQW2xdOq1LMBd3R9bWTkIRG11T93ivYVZ3D-bPE\""
      ttl     = 3600
      comment = "Google site verification"
    }
  }
}
