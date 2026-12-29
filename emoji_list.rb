# frozen_string_literal: true

class Plugin; end unless defined?(Plugin)
module Plugin::Twemoji; end

# twemojiにある画像の一覧。
# どの文字の並びが絵文字になるかという規則は持たない。
# 文字列を書記素クラスタ(見た目の1文字)に分けるのはRubyに、絵文字の種類は一覧に任せる。
class Plugin::Twemoji::EmojiList
  # 直前の文字を、絵文字ではなく普通の文字として表示させる異体字セレクタ
  TEXT_STYLE = "\uFE0E"
  # 直前の文字を絵文字として表示させる異体字セレクタ。
  # 省略されることがあり、画像の名前にも付いていたりいなかったりするので、取り除いて比べる
  EMOJI_STYLE = "\uFE0F"

  # update_emoji.rbが作ったファイルを読む。
  # 1行目がtwemojiのバージョンで、2行目以降が画像の名前(コードポイントを-でつないだもの)。
  def self.load(path)
    version, *names = File.readlines(path, chomp: true)
    new(version, names)
  end

  attr_reader :version

  def initialize(version, names)
    @version = version
    @names = names.to_h { |name| [name.split('-').map(&:hex).pack('U*').delete(EMOJI_STYLE), name] }.freeze
  end

  # ==== Args
  # [character] 書記素クラスタひとつ
  # ==== Return
  # 画像のURL。画像がなければnil
  def url(character)
    return if character.end_with?(TEXT_STYLE)
    name = @names[character.delete(EMOJI_STYLE)]
    "https://cdn.jsdelivr.net/gh/jdecked/twemoji@#{version}/assets/72x72/#{name}.png" if name
  end
end
