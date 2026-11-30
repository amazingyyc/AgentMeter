cask "amazingyyc-agent-meter" do
  arch arm: "arm64", intel: "x86_64"

  version :latest
  sha256 :no_check

  url "https://github.com/amazingyyc/AgentMeter/releases/latest/download/Agent-Meter-#{arch}.zip"
  name "Agent Meter"
  desc "Menu bar monitor for local and SSH coding-agent sessions"
  homepage "https://github.com/amazingyyc/AgentMeter"

  depends_on macos: ">= :sonoma"

  app "Agent Meter.app"

  uninstall quit: "dev.yyc.AgentMeter"
end
