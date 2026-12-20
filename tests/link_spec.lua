---@module 'luassert'

local util = require('tests.util')

describe('link', function()
    it('deduplicates matching inline link icons', function()
        util.setup.text({
            '[![CI](https://github.com/org/repo/badge.svg)](https://github.com/org/repo/actions)',
            '[![](https://github.com/org/repo/badge.svg)](https://github.com/org/repo/actions)',
            '[ ![CI](https://github.com/org/repo/badge.svg) ](https://github.com/org/repo/actions)',
            '![CI](https://github.com/org/repo/badge.svg)',
            '[Actions](https://github.com/org/repo/actions)',
            '[![CI](https://github.com/org/repo/badge.svg)](https://github.com/org/repo/actions) [![Docs](https://github.com/org/repo/docs.svg)](https://github.com/org/repo/wiki)',
        })
        local marks = util.marks()
        marks:add(0, 0, util.link('git'))
        marks:add(1, 0, util.link('git'))
        marks:add(2, 0, util.link('git'))
        marks:add(3, 0, util.link('git'))
        marks:add(4, 0, util.link('git'))
        marks:add(5, 0, util.link('git'))
        marks:add(5, 84, util.link('git'))
        util.assert_view(marks, {
            '󰊤 CI',
            '󰊤',
            '󰊤  CI',
            '󰊤 CI',
            '󰊤 Actions',
            '󰊤 CI 󰊤 Docs',
        })
    end)

    it('preserves distinct and non-adjacent image icons', function()
        util.setup.text({
            '[![CI](https://www.youtube.com/badge.svg)](https://github.com/org/repo/actions)',
            '[Status ![CI](https://github.com/org/repo/badge.svg)](https://github.com/org/repo/actions)',
            '[![CI](https://github.com/org/repo/badge.svg) Status](https://github.com/org/repo/actions)',
            '[![A](https://github.com/org/repo/a.svg) ![B](https://github.com/org/repo/b.svg)](https://github.com/org/repo/actions)',
            '',
            '[',
            '![CI](https://github.com/org/repo/badge.svg)](https://github.com/org/repo/actions)',
            '',
            '[![CI](https://github.com/org/repo/badge.svg)',
            '](https://github.com/org/repo/actions)',
        })
        local marks = util.marks()
        marks:add(0, 0, util.link('git'))
        marks:add(0, 1, util.link('youtube'))
        marks:add(1, 0, util.link('git'))
        marks:add(1, 8, util.link('git'))
        marks:add(2, 0, util.link('git'))
        marks:add(2, 1, util.link('git'))
        marks:add(3, 0, util.link('git'))
        marks:add(3, 1, util.link('git'))
        marks:add(3, 41, util.link('git'))
        marks:add(5, 0, util.link('git'))
        marks:add(6, 0, util.link('git'))
        marks:add(8, 0, util.link('git'))
        util.assert_view(marks, {
            '󰊤 󰗃 CI',
            '󰊤 Status 󰊤 CI',
            '󰊤 󰊤 CI Status',
            '󰊤 󰊤 A 󰊤 B',
            '',
            '󰊤',
            '󰊤 CI',
            '',
            '󰊤 CI',
            '',
        })
    end)

    it('linked image with image_custom disabled', function()
        util.setup.text({
            '[![CI](https://github.com/org/repo/badge.svg)](https://github.com/org/repo/actions)',
        }, { link = { image_custom = false } })
        local marks = util.marks()
        marks:add(0, 0, util.link('git'))
        marks:add(0, 1, util.link('image'))
        util.assert_view(marks, { '󰊤 󰥶 CI' })
    end)

    it('linked image reference style', function()
        util.setup.text({
            '[![CI][badge]][actions]',
            '[![CI](https://github.com/org/repo/badge.svg)][actions]',
            '[![CI][badge]](https://github.com/org/repo/actions)',
            '[![CI](https://github.com/org/repo/badge.svg)][]',
            '',
            '[badge]: https://github.com/org/repo/badge.svg',
            '[actions]: https://github.com/org/repo/actions',
        })
        local marks = util.marks()
        marks:add(0, 0, util.link('link'))
        marks:add(0, 1, util.link('image'))
        marks:add(1, 0, util.link('link'))
        marks:add(1, 1, util.link('git'))
        marks:add(2, 0, util.link('git'))
        marks:add(2, 1, util.link('image'))
        marks:add(3, 1, util.link('git'))
        util.assert_view(marks, {
            '󰌹 󰥶 CI[badge]',
            '󰌹 󰊤 CI',
            '󰊤 󰥶 CI[badge]',
            '󰊤 CI',
            '',
            '[badge]: https://github.com/org/repo/badge.svg',
            '[actions]: https://github.com/org/repo/actions',
        })
    end)

    it('linked image reference style same icon', function()
        util.setup.text({
            '[![CI][badge]][actions]',
            '',
            '[badge]: https://github.com/org/repo/badge.svg',
            '[actions]: https://github.com/org/repo/actions',
        }, { link = { image = '󰌹 ' } })
        local marks = util.marks()
        marks:add(0, 0, util.link('link'))
        util.assert_view(marks, {
            '󰌹 CI[badge]',
            '',
            '[badge]: https://github.com/org/repo/badge.svg',
            '[actions]: https://github.com/org/repo/actions',
        })
    end)

    it('linked image custom highlight and titles', function()
        util.setup.text({
            '[![CI](https://github.com/org/repo/badge.svg "Badge")](https://github.com/org/repo/actions "Actions")',
        }, {
            link = {
                custom = {
                    actions = {
                        icon = '󰊤 ',
                        pattern = 'github%.com/.*/actions',
                        highlight = 'RenderMarkdownSuccess',
                    },
                },
            },
        })
        local marks = util.marks()
        marks:add(0, 0, {
            priority = 9000,
            hl_mode = 'combine',
            virt_text = { { '󰊤 ', 'RmSuccess' } },
            virt_text_pos = 'inline',
        })
        marks:add({ 0, 0 }, { 45, 52 }, util.highlight('title'))
        marks:add({ 0, 0 }, { 91, 100 }, util.highlight('title'))
        util.assert_view(marks, { '󰊤 CI "Badge" "Actions"' })
    end)
end)
