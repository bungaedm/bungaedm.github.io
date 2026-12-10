# JW Blog

Jekyll + [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) 테마. `main`에 push하면 GitHub Actions가 GitHub Pages로 배포합니다.

## 로컬 실행
```sh
export PATH=/opt/homebrew/opt/ruby@3.4/bin:$PATH
bundle install
bundle exec jekyll serve   # http://127.0.0.1:4000
```

## 글 쓰기
`_posts/YYYY-MM-DD-제목.md`

```yaml
---
title: 제목
date: 2026-12-10 12:00:00 +0900
categories: [Statistics, Bayesian]   # 최대 2단계
tags: [r, bayesian]
---
```

- 수식: 인라인·블록 모두 `$$ ... $$` (블록은 앞뒤 빈 줄). 수식 안의 `|`는 `\vert`로.
- 이미지: `/images/...` 경로, 크기는 `![설명](/images/a.png){: width="500" }`
- 박스: 인용문 아래에 `{: .prompt-info }` (`tip`, `warning`, `danger`)
- 접기: `<details markdown="1"><summary>제목</summary> ... </details>`

## 이전 사이트에서 옮겨온 것
`tools/migrate_from_hugo.rb`로 예전 Hugo 블로그(`content/ko`)에서 변환했습니다. `.url-map.yml`은 예전 주소 → 새 주소 대응표입니다.
