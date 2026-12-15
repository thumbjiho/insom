# INSOM — App Store Connect 입력 자료

각 칸의 코드 블록을 그대로 복사해 붙여 넣으면 됩니다. 괄호 안 숫자는 App Store 글자 수 제한입니다.

---

## 1. 앱 정보 (App Information)

**이름 (30)**
```
INSOM
```
> "INSOM"이 이미 쓰이고 있다고 나오면 이걸로:
```
INSOM - Keep Mac Awake
```

**번들 ID**
```
me.umjo.insom
```

**SKU**
```
insom-mac-001
```

**기본 언어**: 한국어 (영어 현지화 추가)

**카테고리**: 기본 — 유틸리티(Utilities) / 보조 — 생산성(Productivity)

**연령 등급**: 모든 질문에 "없음(None)" → 4+

**저작권 (Copyright)**
```
2026 Jiho Um
```

---

## 2. 한국어 (Korean)

**부제 (30)**
```
맥이 잠들지 않게
```

**프로모션 텍스트 (170)**
```
화면 위 작은 공 하나. 켜 두면 맥이 잠들지 않고, 끄면 평소처럼 쉽니다. 발표, 다운로드, 긴 작업 중에 화면이 꺼질 걱정 없이.
```

**설명 (4000)**
```
INSOM은 맥이 잠들지 않게 지켜 주는 작은 공입니다.

공이 빛나는 동안에는 화면도, 맥도 깨어 있습니다. 공을 한 번 누르면 꺼지고, 맥은 평소처럼 잠들 수 있습니다. 발표 중에, 큰 파일을 내려받는 동안, 화면을 켜 둔 채 지켜봐야 할 때 쓰세요.

• 공 하나로 켜고 끄기
마우스를 올리면 창이 나타나고, 평소에는 공만 조용히 떠 있습니다.

• 맨 앞에 고정
자물쇠를 누르면 다른 창 위에 늘 보이도록 고정됩니다.

• 어디서든 단축키로
원하는 단축키를 정해 두면 어떤 앱을 쓰고 있어도 바로 켜고 끕니다. 한글 입력 중에도 그대로 동작합니다.

• 얼마나 깨어 있었는지
공 아래에 켜 둔 시간이 표시됩니다.

• 취향대로
16가지 공 색상, 공 크기와 여백 3단계, 숨 쉬듯 일렁이는 빛, 메뉴 막대 아이콘까지 설정에서 고를 수 있습니다.

INSOM은 어떤 정보도 수집하지 않고 인터넷에 연결하지 않습니다.
```

**키워드 (100, 쉼표로 구분, 띄어쓰기 없이)**
```
잠자기방지,화면꺼짐방지,카페인,깨어있기,절전,슬립,awake,caffeine,amphetamine,sleep,메뉴막대
```

**이번 버전의 새로운 기능**
```
첫 출시입니다.
```

---

## 3. English (U.S.)

**Subtitle (30)**
```
Your Mac, awake.
```

**Promotional Text (170)**
```
One small ball on your screen. Turn it on and your Mac stays awake; turn it off and it rests as usual. No more dimming during talks, downloads or long tasks.
```

**Description (4000)**
```
INSOM is a small glowing ball that keeps your Mac awake.

While the ball glows, your display and your Mac stay awake. Click it once to turn it off and your Mac can sleep as usual. Use it during presentations, long downloads, or whenever you need the screen to stay on.

• One ball, one click
Hover to reveal the window. Otherwise only the ball quietly floats on your desktop.

• Keep it on top
Click the lock to pin INSOM above other windows.

• Toggle from anywhere
Set your own keyboard shortcut and toggle INSOM from any app.

• See how long
The time it has kept your Mac awake is shown under the ball.

• Make it yours
16 ball colors, three sizes and spacings, a gently breathing glow, and an optional menu bar icon.

INSOM collects no data and never connects to the internet.
```

**Keywords (100)**
```
awake,caffeine,amphetamine,sleep,insomnia,display,screen,prevent,stay awake,menu bar,utility
```

**What's New in This Version**
```
First release.
```

---

## 4. URL

**지원 URL (Support URL)**
```
https://ins.umjo.me
```

**마케팅 URL (Marketing URL)**
```
https://ins.umjo.me
```

**개인정보 처리방침 URL (Privacy Policy URL)**
```
https://ins.umjo.me/privacy.html
```

---

## 5. 앱 개인정보 보호 (App Privacy)

"데이터를 수집합니까?" → **아니요, 이 앱에서 데이터를 수집하지 않습니다 (Data Not Collected)**

---

## 6. 심사 정보 (App Review Information)

**로그인 필요**: 아니요 (체크 해제)

**연락처**: 이름·전화·이메일은 직접 입력

**메모 (Notes)**
```
INSOM keeps the Mac awake using IOPMAssertionCreateWithName (PreventUserIdleDisplaySleep and PreventUserIdleSystemSleep) while the ball is on. Click the ball in the main window to toggle it; you can verify with `pmset -g assertions` in Terminal. Hover over the window to reveal the lock button, which keeps the window on top. A global shortcut can be set in Settings (⌘,); it uses RegisterEventHotKey and needs no accessibility permission. The app collects no data and makes no network connections.
```

---

## 7. 스크린샷

`AppStore/Screenshots/` 폴더, 2880×1800 PNG (Mac 규격).

| 로캘 | 파일 (이 순서대로 올리기) |
|---|---|
| 한국어 | `ko-1.png`, `ko-2.png`, `ko-3.png` |
| English | `en-1.png`, `en-2.png`, `en-3.png` |

---

## 8. 제출 순서

1. Xcode에서 `Insom.xcodeproj` 열기 → Settings → Accounts에 개발자 계정이 로그인돼 있는지 확인
2. 상단 메뉴 Product → Archive
3. Organizer 창 → Distribute App → App Store Connect → Upload
   (처음이면 Xcode가 배포 인증서와 프로비저닝 프로파일을 자동으로 만듭니다)
4. https://appstoreconnect.apple.com → 앱 → ＋ 새로운 앱 → macOS, 이름·번들 ID(`me.umjo.insom`)·SKU 입력
5. 위 1~7번 내용을 붙여 넣기
6. "빌드" 칸에서 업로드한 빌드 선택 (업로드 후 처리에 10~30분 걸릴 수 있음)
7. 심사에 제출
