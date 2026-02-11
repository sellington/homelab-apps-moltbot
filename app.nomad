job moltbot {
  datacenters = [homelab]
  type = service

  group app {
    count = 1

    volume moltbot-workspace {
      type      = host
      source    = moltbot-workspace
      read_only = false
    }

    network {
      mode = bridge
      port http {
        to = 3000 
      }
    }

    task moltbot {
      user = root
      driver = docker

      config {
        image = ghcr.io/openclaw/openclaw:2026.1.29
        command = node
        args = [dist/index.js, gateway, --allow-unconfigured, --bind, lan, --port, 3000]
        privileged = true
        mounts = [
          {
            type = bind
            source = /mnt/storage/moltbot
            target = /app/data
          }
        ]
      } 

      volume_mount {
        volume      = moltbot-workspace
        destination = /root/.openclaw/workspace
      }

      template {
        data = <<EOH
{{ with nomadVar nomad/jobs/moltbot }}
DISCORD_TOKEN={{ .DISCORD_TOKEN }}
OPENAI_API_KEY={{ .OPENAI_API_KEY }}
OPENCLAW_GATEWAY_TOKEN={{ .OPENCLAW_GATEWAY_TOKEN }}
{{ end }}
OPENAI_BASE_URL=https://openrouter.ai/api/v1
MODEL=gpt-4
OPENCLAW_CONFIG_PATH=/app/data/openclaw.json
OPENCLAW_STATE_DIR=/app/data/state
EOH
        destination = local/env
        env         = true
      }

      resources {
        cpu    = 500
        memory = 2048
      }
    }
  }
}
