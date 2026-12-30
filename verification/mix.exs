defmodule ExkPasswd.Verification.MixProject do
  use Mix.Project

  def project do
    [
      app: :exk_passwd_verification,
      version: "0.1.0",
      elixir: "~> 1.20",
      elixirc_paths: ["lib", Path.expand("../lib/exk_passwd/padding.ex", __DIR__)],
      deps: [
        # Check the retry decisions against the same code used by both renderers.
        {:sequent, "0.1.0-dev.1", runtime: false}
      ]
    ]
  end
end
