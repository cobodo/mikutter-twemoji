# mikutter-twemoji
[Twemoji](https://github.com/jdecked/twemoji)の絵文字リソースを使って、mikutter上の絵文字を置き換えます。フォントをインストールすることなくカラー絵文字が楽しめます。

# インストール方法
```shell-session
mkdir -p ~/.mikutter/plugin && git clone https://github.com/cobodo/mikutter-twemoji.git ~/.mikutter/plugin/twemoji
```

# 仕組み
文字列をRubyの`String#each_grapheme_cluster`で「見た目の1文字」に分け、Twemojiにある画像の一覧（`emoji.txt`）と突き合わせます。
一覧にない絵文字は、普通の文字のまま表示します。画像は、表示するときにCDN（jsDelivr）から取得します。

# 新しい絵文字に対応する
Twemojiの新しいバージョンが出たら、次のコマンドで`emoji.txt`を更新します。

```shell-session
ruby update_emoji.rb
```

更新したら、テストで確認できます。

```shell-session
gem install test-unit
ruby test/test_emoji_list.rb
```

# ライセンス
絵文字の画像は[Twemoji](https://github.com/jdecked/twemoji)のもので、[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)で提供されています。
このプラグインのコードのライセンスは、[LICENSE](LICENSE)を参照してください。
