# 🎉 Habit Party (투이나우 - ToItNow)

> **"당신의 목표를 현실로 만드는 가장 확실한 방법"**
> 예치금을 걸고 습관을 인증하며, 실패한 사람들의 예치금을 성공 상금으로 돌려받는 강력한 동기부여 플랫폼입니다.

---

## 📱 서비스 소개 (About the Project)
**Habit Party**는 단순한 투두 리스트를 넘어, '돈(포인트)'이라는 강력한 동기를 부여하는 습관 형성 앱입니다. 
아침 7시 기상, 매일 물 2리터 마시기, 헬스장 가기 등 원하는 챌린지에 예치금을 걸고 참여합니다. 매일 사진으로 인증하고, 최종 성공률 85% 이상 달성 시 원금 환급은 물론 추가 상금까지 획득할 수 있습니다.

## ✨ 주요 기능 (Key Features)
* **🔥 예치금 기반 챌린지 시스템**: 포인트를 걸고 파티(챌린지)에 가입하여 목표 달성 의지 극대화
* **📸 사진 및 AI 가상 검증**: 매일 습관을 사진으로 업로드하고 상태를 업데이트하는 인증 시스템
* **💰 완벽한 포인트 경제 (Point Economy)**: 충전(Mock PG) → 소비(스토어/예치금) → 환급(계좌) → 상금 정산(Cloud Functions)까지 이어지는 전체 사이클 구현
* **🛒 스토어 및 아바타**: 모은 포인트로 나만의 아바타 꾸미기 및 '불사조 부활권' 구매 시스템
* **🌍 글로벌 및 테마 지원**: 한국어/영어/일본어 등 다국어 지원 및 시스템 다크/라이트 모드 지원
* **🔔 푸시 알림**: Firebase Cloud Messaging 기반 알림 및 인증 리마인더 기능

## 🛠 기술 스택 (Tech Stack)
* **Frontend**: Flutter (Cross-platform 모바일 및 웹 지원)
* **State Management**: Riverpod (v3+)
* **Backend**: Firebase (Firestore, Authentication, Cloud Functions, Cloud Messaging)
* **Payment**: Mock PG Simulation (실제 결제 모듈 스위칭 대기 상태)

## 📂 프로젝트 구조 (Architecture)
이 프로젝트는 Feature-First (기능별) 아키텍처 패턴을 따르고 있습니다.
```text
lib/
 ├── core/          # 공통 모델, 테마, 유틸리티
 ├── l10n/          # 다국어 번역 파일 (.arb)
 └── features/      # 각 도메인별 기능
      ├── auth/         # 소셜 및 이메일 로그인
      ├── challenge/    # 챌린지 탐색, 상세, 파티, 알림
      ├── home/         # 나의 대시보드 및 오늘 인증할 습관
      ├── payment/      # 포인트 충전, 환급, 영수증 내역
      ├── profile/      # 마이페이지, 설정, 캘린더
      ├── store/        # 아바타 및 부활권 상점
      └── verification/ # 카메라 사진 업로드 및 검증
```

## 🚀 향후 계획 (Roadmap)
- [ ] 실제 결제사(PortOne 등) PG 연동으로 전환
- [ ] Google Cloud Vision API를 활용한 실제 AI 사진 검증
- [ ] 친구 팔로우 및 소셜 응원 피드 기능 추가
- [ ] Apple App Store 및 Google Play Store 정식 출시

---
*본 프로젝트는 단기간 내에 핵심 가설을 검증하기 위해 제작된 MVP(최소 기능 제품)입니다.*
