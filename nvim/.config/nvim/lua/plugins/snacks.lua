return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      layout = { preset = "vertical" },
      sources = {
        explorer = {
          layout = { preset = "sidebar", preview = false },
          hidden = true, -- show hidden files
          ignored = true, -- show git ignored files
          -- the explorer walks the tree itself, so unlike files/grep it does
          -- not get fd's built-in `-E .git`
          exclude = { "*.git" },
        },
        files = {
          hidden = true,
          ignored = true,
          exclude = {
            "*.terraform/",
            ".terraform.lock.hcl",
          },
        },
        grep = {
          hidden = true,
          ignored = true,
          -- `ignored` passes --no-ignore, so mirror the file exclusions
          exclude = {
            "*.terraform/",
            ".terraform.lock.hcl",
          },
        },
      },
    },
    dashboard = {
      sections = {
        { section = "header" },
        -- {
        --   pane = 2,
        --   section = "terminal",
        --   cmd = "colorscript -e square",
        --   height = 5,
        --   padding = 1,
        -- },
        { section = "keys", gap = 1, padding = 1 },
        { pane = 2, icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
        { pane = 2, icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
        {
          pane = 2,
          icon = " ",
          title = "Git Status",
          section = "terminal",
          enabled = function()
            return Snacks.git.get_root() ~= nil
          end,
          cmd = "git status --short --branch --renames",
          height = 5,
          padding = 1,
          ttl = 5 * 60,
          indent = 3,
        },
        { section = "startup" },
      },
      preset = {
        header = [[
          1 : . F 0 $ . H 7 Z : . M 9 @ # . S
          0 ; ' 3 X ; , 8 Q # ; ' P 2 % & ; 5
          Z i +-----------------------+ 3 X K
          2 l | WELCOME TO THE MATRIX | 0 Z L
          S T +-----------------------+ 2 M ;
          X 8 . 2 B 8 . 6 T _ 8 . U 7 * _ 8 5
          C X : 5 N X : 9 Y + X : I 8 ( + X 2
          V @ ; 9 M @ , 0 U = @ , O 9 ) = @ 4
          B # . 0 , # . 2 I [ # . P 0 _ [ # 7
          N % , 2 . % ' 5 O ] % ' { - + ] % 0
       ]],
      },
    },
  },
}
