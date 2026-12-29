#!/usr/bin/env ruby
# frozen_string_literal: true

# twemojiにある画像の一覧を取得して、emoji.txtを更新する。
#   ruby update_emoji.rb [バージョン]
# バージョンを省略すると、最新のものを使う。

require 'json'
require 'open-uri'

API = 'https://data.jsdelivr.com/v1/packages/gh/jdecked/twemoji'
OUTPUT = File.join(__dir__, 'emoji.txt')

def get(url) = JSON.parse(URI.parse(url).read)

version = ARGV[0] || get("#{API}/resolved?specifier=latest")['version']
names = get("#{API}@#{version}?structure=flat")['files'].filter_map { |file| file['name'][%r{\A/assets/72x72/([\h-]+)\.png\z}, 1] }.sort
abort "画像が見つかりませんでした: #{version}" if names.empty?

old_version, *old_names = File.exist?(OUTPUT) ? File.readlines(OUTPUT, chomp: true) : []
File.write(OUTPUT, [version, *names].join("\n") + "\n", mode: 'wb')
puts "#{old_version || 'なし'} → #{version}: 全#{names.size}件 (追加#{(names - old_names).size}件、削除#{(old_names - names).size}件)"
