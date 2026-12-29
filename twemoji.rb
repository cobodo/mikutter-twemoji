# frozen_string_literal: true

require_relative 'emoji_list'

module Plugin::Twemoji
  extend self

  class Twemoji < Diva::Model
    extend Memoist

    register :score_twemoji, name: "Twemoji"
    field.string :description, required: true
    field.uri :url, required: true

    memoize def inline_photo
      Plugin.filtering(:photo_filter, url, [])[1].first
    end

    def inspect
      "twemoji(#{description.codepoints.map{|c| c.to_s(16) }})"
    end

    def path
      "/#{url.host}/#{url.path}?"
    end
  end

  LIST = EmojiList.load(File.join(__dir__, 'emoji.txt'))

  # _str_ を、絵文字とそれ以外の文字列に分ける
  # ==== Return
  # [Array] TwemojiとPlugin::Score::TextNoteの配列
  def parse(str)
    str.each_grapheme_cluster.slice_when { |a, b| LIST.url(a) || LIST.url(b) }.map do |characters|
      url = LIST.url(characters.first)
      if url
        Twemoji.new(description: characters.first, url: Diva::URI.new(url))
      else
        Plugin::Score::TextNote.new(description: characters.join)
      end
    end
  end
end

Plugin.create(:twemoji) do
  filter_score_filter do |model, note, yielder|
    if model != note
      score = Plugin::Twemoji.parse(note.description)
      yielder << score if score.any?(Plugin::Twemoji::Twemoji)
    end
    [model, note, yielder]
  end
end
