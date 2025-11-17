# iOS 앱 기획 PM 에이전트

> **macOS 앱에서 Claude Code와 대화하며 앱 아이디어를 PRD까지 정리하는 시스템**

---

## 🎯 이게 뭔가요?

macOS 앱의 채팅 UI에서 자연스럽게 대화만 하면,
Claude Code가 이 폴더의 규칙을 따라 앱 기획을 체계적으로 정리해줍니다.

```
[당신] "집중 타이머 앱 만들고 싶어요"
  ↓
[Claude] "주로 어떤 상황에서 사용하게 될까요?"
  ↓
[당신] "출퇴근 시간에..."
  ↓
... Q1~Q7 대화 진행 ...
  ↓
[결과] PRD.md, tasks.md 자동 생성
```

---

## 📂 폴더 구조

```
context-ClaudeCode/
├── SYSTEM_CONFIG.json          # 시스템 설정 (macOS 앱이 읽음)
├── MACOS_APP_INTEGRATION.md    # 앱 개발자용 통합 가이드
│
├── system/                      # Claude의 행동 규칙
│   ├── CLAUDE_ENTRYPOINT.md    # ⭐ 매번 읽을 진입점
│   ├── GLOBAL_RULES.md         # F1~F6 포맷, 톤, 길이 정책
│   ├── FLOWS_QA.md             # Q1~Q7 전체 플로우
│   └── system/
│       └── INTERNAL_SLOTS.md   # context.json 슬롯 정의
│
├── agents/                      # 단계별 에이전트
│   ├── agent.discovery.md      # Q1~Q4: 아이디어, 타겟, 페인, 골
│   ├── agent.scenario.md       # Q5: 시나리오 제안
│   ├── agent.features.md       # Q6: 핵심 기능 3개
│   ├── agent.summary.md        # Q7: 최종 소개
│   ├── agent.docs.prd.md       # PRD + 필수 문서 생성
│   ├── agent.docs.tasks.md     # 작업 명세 생성
│   └── agent.patch.md          # 부분 수정 (F5)
│
├── state/                       # 세션 상태
│   ├── context.json            # ⭐ 대화 진행 상태 (계속 업데이트)
│   ├── history.md              # 결정 히스토리
│   └── examples/
│       └── pomodoro-app/       # 완성된 예제
│
├── docs/                        # 최종 출력 (4개 파일)
│   ├── Claude.md               # Claude Code용 프롬프트
│   ├── PRD.md                  # 제품 명세서
│   ├── Task.md                 # 개발 작업 명세
│   └── Task.json               # 작업 명세 JSON (대시보드용)
│
└── template/                    # 템플릿
    ├── Claude.md               # docs/Claude.md 복사 원본
    ├── Task.md                 # 개발 작업 템플릿
    └── Task_json_template.md   # JSON 변환 프롬프트
```

---

## 🚀 빠른 시작 (macOS 앱에서)

### 1. 앱 실행
```
macOS 앱 → 새 프로젝트 시작
```

### 2. 자연스럽게 대화
```
"집중 타이머 앱을 만들고 싶어요"
```

### 3. Claude가 Q1~Q7 가이드
- **Q1**: 앱 아이디어 정리
- **Q2**: 타겟 사용자
- **Q3**: 핵심 페인포인트
- **Q4**: 유저 골 (아하 모먼트)
- **Q5**: 주 사용 시나리오
- **Q6**: 핵심 기능 3개
- **Q7**: 최종 제품 소개

### 4. 문서 자동 생성 (4개 파일)
```
docs/
├── Claude.md   ✅  (template에서 복사)
├── PRD.md      ✅  (context 기반 생성)
├── Task.md     ✅  (template 참조 생성)
└── Task.json   ✅  (JSON 변환)
```

---

## 🎨 작동 원리

### Claude Code의 역할
1. **질문**: 단계별로 명확한 질문
2. **제안**: 사용자가 막히면 Top-1 제안
3. **정리**: context.json에 구조화 저장
4. **생성**: PRD 등 문서 자동 작성

### 특별한 점
- **Top-1 원칙**: 여러 옵션 나열 안 함, 최선의 1가지만 제안
- **파트너 톤**: 가르치지 않고 함께 정리
- **중단 가능**: 언제든 멈추고 이어서 시작
- **투명성**: context.json 보면 현재 상태 확인

---

## 📐 대화 포맷

### F1: 질문 (Q1~Q4)
```
[인지] 집중 타이머 앱을 만들고 싶으시군요.
[질문] 주로 어떤 상황에서 사용하게 될까요?
[예시] 예: 업무 중 / 공부할 때 / 휴식 타이밍
[선택] 잘 모르시겠으면 제가 제안해드릴게요.
```

### F2: 제안 (Q5~Q6)
```
[최적 제안]
이 앱은 출퇴근 시간의 짧은 집중을 돕는 것으로 잡으면 어떨까요?
원터치 시작, 끝나면 즉시 피드백, 누적 기록 확인...

[확정]
이 방향으로 갈까요? / 수정 / 다른 방향
```

### F6: 최종 소개 (Q7)
```
# 앱 한줄 소개
20대 직장인이 출퇴근 시간에 원터치로 집중을 시작하고...

# 주 사용 시나리오
[진입] → [홈] → [시작] → [완료] → [기록]

# 핵심 기능
- 원터치 시작
- 완료 배지
- 누적 통계
```

---

## 🛠️ macOS 앱 개발자용

자세한 통합 가이드는 [MACOS_APP_INTEGRATION.md](MACOS_APP_INTEGRATION.md) 참고

### 핵심 체크리스트
- [ ] `SYSTEM_CONFIG.json` 읽기
- [ ] `system/CLAUDE_ENTRYPOINT.md` 매번 로드
- [ ] `state/context.json` 관리
- [ ] 단계별 agent 파일 동적 로드
- [ ] Claude API 시스템 프롬프트 구성

---

## 📊 예제 보기

### 완성된 샘플: 포모도로 앱
```
state/examples/pomodoro-app/
├── conversation.md   # Q1~Q7 대화 예시
└── context.json      # 최종 상태
```

---

## 🎯 성공 사례

### Before (기존 기획)
- 막연한 아이디어 "타이머 앱"
- 어디서부터 시작할지 모름
- PRD 쓰는데 며칠 소요

### After (이 시스템)
- 30분 대화로 명확한 방향
- context.json에 구조화된 요구사항
- PRD.md 자동 생성

---

## ⚙️ 설정 (선택사항)

### context.json 직접 수정
```json
{
  "persona": "20대 직장인",
  "core_pain": "설정이 번거로워 시작을 못함",
  "q_status": {
    "q1_done": true,
    "q2_done": true
  }
}
```

### 진행 상태 초기화
```bash
# context.json 백업
cp state/context.json state/context.backup.json

# 초기화
rm state/context.json
```

---

## 🤝 기여

이 시스템 개선 아이디어:
1. agent 파일 개선 (더 나은 질문/제안)
2. 새로운 포맷 추가 (F7, F8 등)
3. 다른 분야 확장 (웹앱, 비즈니스 모델 등)

---

## 📝 라이센스

MIT License

---

## 💬 문의

- 문제 발생 시: GitHub Issues
- 개선 제안: Pull Request

---

**Happy Planning! 🚀**
