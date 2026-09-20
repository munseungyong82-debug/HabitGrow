import json
import os

arb_dir = 'lib/l10n'
files = {
    'ko': {
        'settingsSectionDisplay': '디스플레이 및 보안',
        'settingsDarkMode': '다크모드 (화면 테마)',
        'settingsDarkModeSub': '어두운 테마를 사용합니다.',
        'settingsAppLockSub': '앱 실행 시 생체 인식을 요구합니다.',
        'settingsPushNotifications': '푸시 알림 수신',
        'settingsPushNotiSub': '챌린지 인증 시간 및 파티 소식 알림',
        'settingsSectionAccount': '계정 관리',
        'settingsDeleteAccount': '회원 탈퇴',
        'settingsVersionInfo': '버전 정보'
    },
    'en': {
        'settingsSectionDisplay': 'Display & Security',
        'settingsDarkMode': 'Dark Mode (Theme)',
        'settingsDarkModeSub': 'Use a darker theme.',
        'settingsAppLockSub': 'Require biometrics to open app.',
        'settingsPushNotifications': 'Push Notifications',
        'settingsPushNotiSub': 'Reminders for challenges and party news',
        'settingsSectionAccount': 'Account Management',
        'settingsDeleteAccount': 'Delete Account',
        'settingsVersionInfo': 'Version Info'
    },
    'ja': {
        'settingsSectionDisplay': 'ディスプレイとセキュリティ',
        'settingsDarkMode': 'ダークモード（テーマ）',
        'settingsDarkModeSub': '暗いテーマを使用します。',
        'settingsAppLockSub': 'アプリ起動時に生体認証を要求します。',
        'settingsPushNotifications': 'プッシュ通知を受信',
        'settingsPushNotiSub': 'チャレンジの認証時間とパーティのお知らせ',
        'settingsSectionAccount': 'アカウント管理',
        'settingsDeleteAccount': '退会する',
        'settingsVersionInfo': 'バージョン情報'
    },
    'zh': {
        'settingsSectionDisplay': '显示与安全',
        'settingsDarkMode': '深色模式（主题）',
        'settingsDarkModeSub': '使用深色主题。',
        'settingsAppLockSub': '启动应用时需要生物识别。',
        'settingsPushNotifications': '接收推送通知',
        'settingsPushNotiSub': '挑战认证时间和派对消息通知',
        'settingsSectionAccount': '账户管理',
        'settingsDeleteAccount': '注销账户',
        'settingsVersionInfo': '版本信息'
    },
    'es': {
        'settingsSectionDisplay': 'Pantalla y Seguridad',
        'settingsDarkMode': 'Modo Oscuro (Tema)',
        'settingsDarkModeSub': 'Usar un tema oscuro.',
        'settingsAppLockSub': 'Requerir biometría al abrir la app.',
        'settingsPushNotifications': 'Notificaciones Push',
        'settingsPushNotiSub': 'Recordatorios para retos y noticias',
        'settingsSectionAccount': 'Gestión de Cuenta',
        'settingsDeleteAccount': 'Eliminar Cuenta',
        'settingsVersionInfo': 'Información de Versión'
    }
}

for lang, data in files.items():
    file_path = os.path.join(arb_dir, f'app_{lang}.arb')
    if os.path.exists(file_path):
        with open(file_path, 'r', encoding='utf-8') as f:
            arb_data = json.load(f)
        arb_data.update(data)
        with open(file_path, 'w', encoding='utf-8') as f:
            json.dump(arb_data, f, ensure_ascii=False, indent=2)

print('Updated translations')
