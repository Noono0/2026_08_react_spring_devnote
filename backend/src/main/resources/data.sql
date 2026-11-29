-- ============================================================================
-- 학습용 초기 데이터 (서버가 켜질 때마다 schema.sql 다음에 실행된다 — application.yml의 spring.sql.init)
--
-- ★ INSERT IGNORE: 같은 기본 키(번호)의 행이 이미 있으면 오류 없이 건너뛴다.
--   그래서 여러 번 실행해도 데이터가 중복되지 않고, 사용자가 고친 내용도 덮어쓰지 않는다.
--   반대로 이 파일의 값을 바꿔도 이미 만들어진 DB에는 반영되지 않는다(새 DB에서만 적용).
--
-- ★ 이 파일에는 앱이 동작하는 데 꼭 필요한 기초 데이터(회원·등급·권한)만 둔다.
--   예시 글·샘플 데이터, 기존 DB를 고치는 UPDATE·마이그레이션 쿼리는 넣지 않는다.
--   그런 쿼리는 파일로 남기지 않고, 쿼리문을 먼저 확인받은 뒤 대상 DB에 직접 실행한다.
-- ============================================================================

-- 회원. 1번은 서버 시작 시 슈퍼관리자(admin)로 채워진다(InitialSuperAdministratorInitializer).
-- 2~4번은 X-Member-Id 헤더로 "다른 회원인 척" 권한·소유권을 연습할 때 쓰는 계정이다.
INSERT IGNORE INTO members (member_id, email, member_name, member_role)
VALUES
    (1, 'user@example.com', '일반 사용자', 'USER'),
    (2, 'manager@example.com', '팀 관리자', 'USER'),
    (3, 'admin@example.com', '시스템 관리자', 'ADMIN'),
    (4, 'readonly@example.com', '조회 전용', 'USER');

-- 회원 등급표(관리자 화면에서 이름·기준 점수 변경 가능)
INSERT IGNORE INTO member_grades (grade_code, grade_name, minimum_points, sort_order) VALUES
    ('BRONZE', '브론즈', 0, 1),
    ('SILVER', '실버', 100, 2),
    ('GOLD', '골드', 500, 3),
    ('PLATINUM', '플래티넘', 1500, 4),
    ('DIAMOND', '다이아', 5000, 5);

-- 기능 권한 목록과 역할별 기본 허용 값(슈퍼관리자는 전부, 관리자는 일부)
INSERT IGNORE INTO permissions (permission_code, permission_name, permission_description) VALUES
    ('PORTFOLIO_EDIT', '포트폴리오 편집', '홈 소개와 포트폴리오 섹션을 편집합니다.'),
    ('HISTORY_EDIT', '업무 History 편집', '업무·트러블슈팅 글을 작성하고 관리합니다.'),
    ('POLL_MANAGE', '투표 관리', '투표를 생성하고 종료합니다.'),
    ('MEMBER_MANAGE', '회원 관리', '회원 상태·등급·역할을 관리합니다.'),
    ('GRADE_MANAGE', '등급 관리', '회원 등급 기준을 관리합니다.'),
    ('PERMISSION_MANAGE', '권한 관리', '역할별 기능 권한을 관리합니다.'),
    ('ANALYTICS_VIEW', '방문 통계 조회', '일간·월간 방문 통계를 확인합니다.');

INSERT IGNORE INTO role_permissions (member_role, permission_code, allowed_yn)
SELECT 'SUPER_ADMIN', permission_code, 'Y' FROM permissions;

INSERT IGNORE INTO role_permissions (member_role, permission_code, allowed_yn) VALUES
    ('ADMIN', 'POLL_MANAGE', 'Y'),
    ('ADMIN', 'MEMBER_MANAGE', 'Y'),
    ('ADMIN', 'ANALYTICS_VIEW', 'Y');
