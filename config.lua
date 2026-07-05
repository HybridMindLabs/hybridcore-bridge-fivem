Config = {}

-- Your HybridCore site base URL (no trailing slash).
Config.BaseUrl = 'https://your-community.com'

-- Per-server bridge token from Admin -> Servers -> (server) -> Bridge.
-- Starts with hcb_ and is shown only once when generated.
Config.Token = 'none'

-- How often (seconds) to poll the site for new commands. Minimum 2.
Config.PollInterval = 5

-- true = print debug output to the server console.
Config.Debug = false
