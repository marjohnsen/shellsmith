return {
  {
    "olimorris/codecompanion.nvim",
    version = "^18.0.0",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },

    opts = {
      display = {
        diff = {
          provider = "inline",
          provider_opts = {
            inline = { layout = "buffer" },
          },
        },
      },

      interactions = {
        chat = {
          tools = {
            opts = {
              default_tools = {
                "full_stack_dev",
              },
            },

            read_file = {
              opts = {
                require_approval_before = false,
              },
            },

            grep_search = {
              opts = {
                require_approval_before = false,
              },
            },
          },
        },
      },

      -- Global rules for all repositories
      rules = {
        global = {
          description = "Global CodeCompanion instructions",
          files = {
            "~/Repositories/codecompanion_system_prompt.md",
          },
        },

        opts = {
          chat = {
            enabled = true,
            autoload = "global",
          },
        },
      },
    },

    keys = {
      { "<leader>aa", "<cmd>CodeCompanionActions<CR>", mode = { "n", "v" }, desc = "CodeCompanion Actions" },
      { "<leader>ac", "<cmd>CodeCompanionChat Toggle<CR>", mode = { "n", "v" }, desc = "CodeCompanion Chat Toggle" },
      { "<leader>ai", "<cmd>CodeCompanion<CR>", mode = { "n", "v" }, desc = "CodeCompanion Inline" },
      { "<leader>am", "<cmd>CodeCompanionCmd<CR>", mode = "n", desc = "CodeCompanion Cmd" },
      { "<leader>av", "<cmd>CodeCompanionChat Add<CR>", mode = "v", desc = "CodeCompanion Add to Chat" },
      { "<leader>ae", ":'<,'>CodeCompanion /explain<CR>", mode = "v", desc = "Explain selection" },
      { "<leader>af", ":'<,'>CodeCompanion /fix<CR>", mode = "v", desc = "Fix selection" },
      { "<leader>at", ":'<,'>CodeCompanion /tests<CR>", mode = "v", desc = "Generate tests" },
    },
  },
}
