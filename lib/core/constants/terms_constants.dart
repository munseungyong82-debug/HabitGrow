String getTermsOfServiceText(String locale) {
  switch (locale) {
    case 'en':
      return '''Article 1 (Purpose)
These terms outline the rights, obligations, and responsibilities between the company and users of HabitGrow.

Article 2 (Challenge and Deposit)
1. Users participate in a challenge by depositing a set amount.
2. If successful, users receive their deposit back with extra rewards.
[RED]3. If failed (under 85%), the deposit is partially or fully confiscated and distributed to successful users.[/RED]

Article 3 (Prohibited Actions)
1. Users must submit authentic photos or videos.
[RED]2. Using AI, manipulated images, or macros will result in immediate disqualification and deposit confiscation.[/RED]''';
    case 'ja':
      return '''第1条 (目的)
本規約は、HabitGrowの会社とユーザー間の権利、義務などを規定します。

第2条 (チャレンジと保証金)
1. ユーザーは保証金を預けてチャレンジに参加します。
2. 成功した場合、保証金と共に報酬を受け取ります。
[RED]3. 失敗(85%未満)した場合、保証金は没収され、成功したユーザーに分配されます。[/RED]

第3条 (禁止行為)
1. ユーザーは本人が直接撮影した写真を提出する必要があります。
[RED]2. 他人の写真の盗用、画像の加工、マクロなどの不正行為がAIによって摘発された場合、即座に資格が剥奪され、保証金が没収されます。[/RED]''';
    case 'zh':
      return '''第一条 (目的)
本条款旨在规定HabitGrow公司与用户之间的权利和义务。

第二条 (挑战与押金)
1. 用户通过支付押金参与挑战。
2. 挑战成功后，用户将收回押金并获得额外奖励。
[RED]3. 若失败（完成率低于85%），押金将被部分或全部没收，并分配给成功的用户。[/RED]

第三条 (禁止行为)
1. 用户必须提交本人直接拍摄的照片。
[RED]2. 盗用他人照片、伪造图片或使用宏等作弊行为若被AI检测出，将立即取消资格并没收押金。[/RED]''';
    case 'es':
      return '''Artículo 1 (Propósito)
Estos términos describen los derechos y obligaciones entre la empresa y los usuarios de HabitGrow.

Artículo 2 (Reto y Depósito)
1. Los usuarios participan en un reto depositando una cantidad.
2. Si tienen éxito, reciben el depósito con recompensas.
[RED]3. Si fallan (menos del 85%), el depósito será confiscado y distribuido a los ganadores.[/RED]

Artículo 3 (Acciones prohibidas)
1. Los usuarios deben subir fotos o videos auténticos.
[RED]2. El uso de IA, fotos manipuladas o macros resultará en descalificación inmediata y pérdida del depósito.[/RED]''';
    case 'ko':
    default:
      return '''제1조 (목적)
본 약관은 해빗그로우(HabitGrow)가 제공하는 모바일 앱 서비스와 관련하여 회사와 회원 간의 권리, 의무를 규정함을 목적으로 합니다.

제2조 (챌린지 참여 및 예치금)
1. 회원은 목표(챌린지)에 예치금을 걸고 참여합니다.
2. 챌린지 성공 시, 예치금의 전부 또는 일부를 환급하며 추가 보상을 지급합니다.
[RED]3. 챌린지 85% 미만 달성 등 실패 시, 예치금은 부분 환급되거나 전액 몰수되며 다른 성공한 회원의 상금으로 분배됩니다.[/RED]

제3조 (부정행위 금지)
1. 회원은 챌린지 인증 시 반드시 본인이 직접 수행한 사진이나 영상을 제출해야 합니다.
[RED]2. 타인의 사진 도용, 조작된 이미지 사용, 매크로 등 부정한 방법으로 인증을 통과하려는 행위가 AI에 의해 적발될 경우, 즉시 자격을 박탈하고 예치금을 몰수합니다.[/RED]''';
  }
}

String getPrivacyPolicyText(String locale) {
  switch (locale) {
    case 'en':
      return '''1. Purpose of Collection
We collect personal info to manage accounts and services.
[RED]Data is used for AI photo verification and machine learning.[/RED]

2. Retention Period
- Account info: Destroyed upon deletion.
[RED]- Verification photos: Destroyed within 30 days after challenge ends.[/RED]

3. Third-party Sharing
[RED]We may send images to Google Vision API for AI verification. They are destroyed immediately after verification.[/RED]''';
    case 'ja':
      return '''1. 収集の目的
会社は会員管理およびサービス提供のために情報を収集します。
[RED]画像データはAI画像検証および機械学習に使用されます。[/RED]

2. 保持期間
- 会員情報: 退会時に即時破棄。
[RED]- 認証写真: チャレンジ終了後30日以内に破棄。[/RED]

3. 第三者提供
[RED]AI検証のため、Google Vision APIに画像を一時的に送信する場合があります。検証後ただちに破棄されます。[/RED]''';
    case 'zh':
      return '''1. 收集目的
公司收集个人信息以进行会员管理和提供服务。
[RED]图像数据用于AI照片验证和机器学习。[/RED]

2. 保留期限
- 会员信息：注销时立即销毁。
[RED]- 认证照片：挑战结束后30天内销毁。[/RED]

3. 第三方提供
[RED]为进行AI验证，我们可能会将图像临时发送至Google Vision API。验证后立即销毁。[/RED]''';
    case 'es':
      return '''1. Propósito de recolección
Recolectamos información para gestionar cuentas y servicios.
[RED]Los datos se usan para verificación de fotos con IA.[/RED]

2. Período de retención
- Cuenta: Eliminada al darse de baja.
[RED]- Fotos de verificación: Eliminadas 30 días después del reto.[/RED]

3. Terceros
[RED]Podemos enviar imágenes a Google Vision API para verificación de IA. Se destruyen inmediatamente después.[/RED]''';
    case 'ko':
    default:
      return '''1. 수집하는 개인정보 항목 및 목적
짐솔루션(JIM SOLUTION, 개발자 Kenneth Mun)은 해빗그로우(HabitGrow) 서비스 제공을 위해 최소한의 개인정보를 수집합니다.
- 수집 항목: 이메일 주소, 이름/닉네임, 기기 식별자, 결제 기록(구독 시), 앱 사용 기록
- 이용 목적: 회원 식별, 인앱 결제(구독) 처리, 습관 관리 및 루틴 알림 제공, 서비스 개선

2. 보유기간 및 파기
- 이용 목적이 달성되거나 회원 탈퇴(계정 삭제)를 요청하는 경우 지체 없이 즉시 파기합니다.

3. 제3자 제공 및 위탁
서비스는 원칙적으로 이용자의 개인정보를 외부에 제공하지 않으나, 인프라 운영을 위해 아래 서비스를 이용합니다.
- Google Play Services (인앱 결제 및 스토어 연동)
- Firebase (Google LLC - 데이터베이스 및 로그인 연동)
- RevenueCat (구독 결제 관리)

4. 개인정보 보호책임자
- 담당자: Kenneth Mun (munseungyong82@gmail.com)''';
  }
}
