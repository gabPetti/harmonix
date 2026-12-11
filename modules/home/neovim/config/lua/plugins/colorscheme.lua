return {
  {
    "folke/tokyonight.nvim",
    priority = 1000, -- load before anything that sets highlights
    opts = {
      style = "night",
      -- Transparency has to be opted into per surface: the base flag leaves
      -- sidebars and floats opaque, which looks wrong over a translucent kitty.
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
      on_highlights = function(hl, c)
        -- Light text on tokyonight's hot-pink label is hard to read at a
        -- glance, and the label is the one character flash needs you to read.
        hl.FlashLabel = { bg = c.magenta2, fg = c.black, bold = true }
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },
}
