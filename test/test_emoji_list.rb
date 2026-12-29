# frozen_string_literal: true

require 'test/unit'
require_relative '../emoji_list'

class TC_EmojiList < Test::Unit::TestCase
  LIST = Plugin::Twemoji::EmojiList.load(File.join(__dir__, '..', 'emoji.txt'))

  def names(str)
    str.each_grapheme_cluster.map { |c| LIST.url(c)&.slice(%r{([\h-]+)\.png\z}, 1) }
  end

  test '一覧にある全ての画像を引ける' do
    images = File.readlines(File.join(__dir__, '..', 'emoji.txt'), chomp: true).drop(1)
    assert_equal(images, images.map { |name| names(name.split('-').map(&:hex).pack('U*')) }.map(&:first))
    assert_empty(images.select { |name| name.split('-').map(&:hex).pack('U*').each_grapheme_cluster.count != 1 })
  end

  test '複数の文字からなる絵文字をひとつとして扱う' do
    assert_equal(%w[1f468-200d-1f469-200d-1f467 1f1ef-1f1f5 1f1fa-1f1f8 1f44d-1f3fd 31-20e3], names('👨‍👩‍👧🇯🇵🇺🇸👍🏽1️⃣'))
  end

  test '異体字セレクタの有無によらず引ける' do
    assert_equal(%w[2764 2764], names("\u2764\uFE0F\u2764"))
    assert_equal(names("\u{1F3F3}\uFE0F\u200D\u{1F308}"), names("\u{1F3F3}\u200D\u{1F308}"))
  end

  test '文字として表示する指定があれば画像にしない' do
    assert_equal([nil], names("\u2764\uFE0E"))
  end

  test '普通の文字は画像にしない' do
    assert_empty(names('あa1#漢').compact)
  end
end
