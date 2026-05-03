# Sinatra + ERB チュートリアル — Todo List App 実装プラン

## Context

SinatraとERBを初めて触る学習者が、主要機能を段階的に体験できるよう、  
**シンプルなTodoリストアプリ**を6フェーズで構築する。  
各フェーズは前のフェーズに積み重なり、最終的にSinatra・ERBの主要機能をすべてカバーする。

---

## 完成時のファイル構成

```
sinatra-play/
├── Gemfile
├── app.rb
├── views/
│   ├── layout.erb
│   ├── index.erb
│   ├── new.erb
│   └── _todo_item.erb
└── public/
    └── style.css
```

---

## Phase 1 — セットアップ & Hello World

**学ぶこと:** Gemfile、Sinatraの最小構成、`get '/'` ルート

### 作成するファイル

**`Gemfile`**
```ruby
source 'https://rubygems.org'

gem 'sinatra'
gem 'webrick'  # Ruby 3.x では明示的に必要
```

**`app.rb`**
```ruby
require 'sinatra'

get '/' do
  'Hello, Sinatra!'
end
```

### 起動・確認
```bash
bundle install
bundle exec ruby app.rb
# http://localhost:4567 → "Hello, Sinatra!" が表示される
```

### 教えるポイント
- `get '/' do ... end` はHTTP GETへの応答を定義するDSL
- ブロックの最後の値がHTTPレスポンスのボディになる
- デフォルトポートは `4567`（Railsの3000と異なる）

---

## Phase 2 — 最初のERBテンプレート

**学ぶこと:** `erb :template_name`、`views/` ディレクトリ、`<%= %>` と `<% %>`、インスタンス変数

### 修正・追加するファイル

**`app.rb`（修正）**
```ruby
require 'sinatra'

TODOS = []

get '/' do
  @todos = TODOS
  erb :index
end
```

**`views/index.erb`（新規）**
```erb
<h1>Todo リスト</h1>

<p>現在のTodo数: <%= @todos.length %></p>

<% if @todos.empty? %>
  <p>Todoがありません。</p>
<% else %>
  <ul>
    <% @todos.each do |todo| -%>
      <li><%= todo[:title] %></li>
    <% end -%>
  </ul>
<% end %>
```

### ERBタグ早見表

| タグ | 用途 | HTMLへの出力 |
|------|------|------------|
| `<%= 式 %>` | 式の結果を出力 | あり |
| `<% コード %>` | コードを実行するだけ | なし |
| `<% コード -%>` | 実行 + 末尾の改行を除去 | なし |

### 教えるポイント
- `erb :index` は `views/index.erb` を探す（命名規則）
- ルートで `@todos = TODOS` とセットしたインスタンス変数は、テンプレート内でそのまま使える

---

## Phase 3 — レイアウト

**学ぶこと:** `views/layout.erb` の自動適用、`<%= yield %>`、静的ファイル配信

### 追加するファイル

**`views/layout.erb`（新規）**
```erb
<!DOCTYPE html>
<html lang="ja">
<head>
  <meta charset="UTF-8">
  <title>My Todo App</title>
  <link rel="stylesheet" href="/style.css">
</head>
<body>
  <header>
    <nav>
      <a href="/">ホーム</a>
      <a href="/todos/new">新しいTodoを追加</a>
    </nav>
  </header>

  <main>
    <%= yield %>
  </main>

  <footer>
    <p>Sinatra Todo App</p>
  </footer>
</body>
</html>
```

**`public/style.css`（新規）**
```css
body { font-family: sans-serif; max-width: 600px; margin: 40px auto; padding: 0 20px; }
nav a { margin-right: 10px; }
.flash-success { background: #d4edda; padding: 10px; border-radius: 4px; color: #155724; }
.flash-error   { background: #f8d7da; padding: 10px; border-radius: 4px; color: #721c24; }
.done { text-decoration: line-through; color: #888; }
```

**`views/index.erb`（修正）** — `<h1>` 以下のコンテンツだけに整理（`<html>` タグ不要）

### 教えるポイント
- `views/layout.erb` が存在すれば自動的にレイアウトとして使われる（設定不要）
- `<%= yield %>` の部分に各ルートの `erb :xxx` の結果が挿入される
- `public/` ディレクトリのファイルは `/style.css` のように直接参照できる

---

## Phase 4 — ルートパラメータ & フォーム

**学ぶこと:** POST ルート、`params[]`、`:id` ルートパラメータ、`redirect`、`halt`

### 追加するファイル・修正

**`app.rb`（ルート追加）**
```ruby
get '/todos/new' do
  erb :new
end

post '/todos' do
  title = params['title'].to_s.strip
  halt 400, 'タイトルを入力してください' if title.empty?
  TODOS << { id: Time.now.to_i, title: title, done: false }
  redirect '/'
end

post '/todos/:id/toggle' do
  id = params['id'].to_i
  todo = TODOS.find { |t| t[:id] == id }
  halt 404, 'Not found' unless todo
  todo[:done] = !todo[:done]
  redirect '/'
end

post '/todos/:id/delete' do
  id = params['id'].to_i
  TODOS.reject! { |t| t[:id] == id }
  redirect '/'
end
```

**`views/new.erb`（新規）**
```erb
<h1>新しいTodoを追加</h1>

<form action="/todos" method="post">
  <label for="title">タイトル:</label>
  <input type="text" id="title" name="title" placeholder="例: 牛乳を買う" autofocus>
  <button type="submit">追加する</button>
</form>
```

**`views/index.erb`（修正）** — toggle・deleteボタン用のフォームを追加

### 教えるポイント
- `params['title']` でフォームの `name="title"` の値が取れる（**文字列キー**）
- `params['id']` はURLから来るが**文字列**なので `.to_i` が必要
- `redirect '/'` はHTTP 302でブラウザを転送する
- `halt 400, 'メッセージ'` はその場でレスポンスを返し、ブロックの残りを実行しない
- HTMLフォームはGET/POSTしか送れないため、PUT/DELETEはPOSTで代用する

---

## Phase 5 — セッション & フラッシュメッセージ

**学ぶこと:** `enable :sessions`、`session[:key]`、フラッシュメッセージパターン

### `app.rb` に追加

```ruby
require 'securerandom'

enable :sessions
set :session_secret, ENV.fetch('SESSION_SECRET') { SecureRandom.hex(64) }

def flash_set(type, message)
  session[:flash] = { type: type, message: message }
end

def flash_get
  session.delete(:flash)
end

get '/' do
  @todos = TODOS
  @flash = flash_get
  erb :index
end

post '/todos' do
  title = params['title'].to_s.strip
  if title.empty?
    flash_set(:error, 'タイトルを入力してください')
    redirect '/todos/new'
  else
    TODOS << { id: Time.now.to_i, title: title, done: false }
    flash_set(:success, "「#{title}」を追加しました！")
    redirect '/'
  end
end
# toggle・delete ルートにも flash_set を追加
```

**`views/index.erb` と `views/new.erb`（修正）** — フラッシュ表示を追加
```erb
<% if @flash -%>
  <div class="flash-<%= @flash[:type] %>">
    <%= @flash[:message] %>
  </div>
<% end -%>
```

### 教えるポイント
- `enable :sessions` でRackのクッキーセッションが有効になる
- `session.delete(:flash)` で「読んだ瞬間に消える」一度きりのフラッシュを実現
- 現状は各ルートで `@flash = flash_get` を書く必要がある → Phase 6で解決

---

## Phase 6 — Before フィルタ & Helpers（最終版）

**学ぶこと:** `before` フィルタ、`helpers do` ブロック、ERBパーシャル

### `app.rb`（最終版）主要な変更点

```ruby
helpers do
  def flash_set(type, message)
    session[:flash] = { type: type, message: message }
  end

  def flash_get
    session.delete(:flash)
  end

  def h(text)
    Rack::Utils.escape_html(text.to_s)  # XSS対策
  end

  def done_count
    TODOS.count { |t| t[:done] }
  end
end

before do
  @flash = flash_get  # 全ルートで自動セット
end
```

**`views/layout.erb`（最終版）** — `@flash` をここに集約
```erb
<% if @flash -%>
  <div class="flash-<%= @flash[:type] %>">
    <%= @flash[:message] %>
  </div>
<% end -%>

<%= yield %>
```

フッターを動的に:
```erb
<p>Sinatra Todo App — 完了: <%= done_count %> / <%= TODOS.length %> 件</p>
```

**`views/_todo_item.erb`（新規）** — パーシャル
```erb
<li class="<%= todo[:done] ? 'done' : '' %>">
  <%= h(todo[:title]) %>
  <form action="/todos/<%= todo[:id] %>/toggle" method="post" style="display:inline">
    <button type="submit"><%= todo[:done] ? '未完了に戻す' : '完了' %></button>
  </form>
  <form action="/todos/<%= todo[:id] %>/delete" method="post" style="display:inline">
    <button type="submit">削除</button>
  </form>
</li>
```

**`views/index.erb`（最終版）** — パーシャルを使用
```erb
<h1>Todo リスト</h1>
<% if @todos.empty? %>
  <p>Todoがありません。<a href="/todos/new">追加する</a></p>
<% else %>
  <ul>
    <% @todos.each do |todo| -%>
      <%= erb :_todo_item, layout: false, locals: { todo: todo } %>
    <% end -%>
  </ul>
<% end %>
```

### 教えるポイント
- `before do ... end` は**すべてのルートの前**に実行される
- `helpers do` で定義したメソッドは**ルートブロックとERBテンプレートの両方**で使える
- パーシャルは `_` で始めるのが慣習。`layout: false` を必ず指定する
- `locals: { todo: todo }` でパーシャルにローカル変数を渡す（インスタンス変数に依存させない）
- `h()` ヘルパーはXSS対策。ユーザー入力を表示するときは必ず使う

---

## つまずきやすいポイント（トラップ）

| 落とし穴 | 原因 | 対処 |
|----------|------|------|
| `params[:title]` が `nil` | paramsのキーは**文字列** | `params['title']` を使う |
| `:id` の比較が合わない | URLから来る値は**文字列** | `.to_i` で整数に変換 |
| パーシャルが二重になる | `layout: false` を忘れた | `erb :_partial, layout: false` |
| サーバー再起動で全Todo消える | `TODOS = []` はメモリ上 | 学習中は仕様として受け入れる |

---

## 実装カバレッジ確認

| 機能 | フェーズ |
|------|--------|
| GET / POST ルート | Phase 1, 4 |
| `:id` ルートパラメータ | Phase 4 |
| `erb :template` | Phase 2 |
| `views/layout.erb` + `yield` | Phase 3 |
| セッション + フラッシュ | Phase 5 |
| `before` フィルタ | Phase 6 |
| `helpers do` | Phase 6 |
| `redirect` / `halt` | Phase 4 |
| ERB `<%= %>` / `<% %>` / `-%>` | Phase 2 |
| インスタンス変数渡し | Phase 2 |
| `.each` / `if/else` in ERB | Phase 2 |
| パーシャル `layout: false` | Phase 6 |

---

## Verification

各フェーズ終了時に以下を確認する:
1. `bundle exec ruby app.rb` でサーバーが起動する
2. ブラウザで `http://localhost:4567` にアクセスできる
3. 各操作（追加・完了・削除）が正しく動作する
4. フラッシュメッセージが一度だけ表示され、リロードで消える
5. 空タイトルで送信するとエラーフラッシュが表示される
