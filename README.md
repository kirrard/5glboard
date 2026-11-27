# 5GL JSP 게시판 — 원본 3개 기반 수정본

## 파일
- app/index.jsp: 번호·제목·작성자·작성일 목록. 내용 SELECT/출력 안 함. 제목 클릭 → view.jsp?id=번호
- app/view.jsp: 제목·작성자·작성일·본문 상세. 줄바꿈 유지.
- app/write.jsp: 기존 디자인의 작성 폼, CSRF 토큰 추가.
- app/write_process.jsp: POST 저장 후 목록으로 이동.
- app/WEB-INF/jspf/common.jspf: HTML 이스케이프·DB 연결·CSRF 공통 함수.
- app/WEB-INF/lib/mariadb-java-client-3.5.3.jar: 실제 MariaDB JDBC 드라이버.
- schema.sql: 요청받은 board 테이블. reg_date DATETIME, utf8mb4 유지. DROP 없음.
- board.war: app/을 패키징한 배포 파일. Docker 빌드는 app/ 사용.
- TEST_RESULTS.txt: 로컬 실행 결과와 미검증 범위.

## 1. DB 준비
기존 MariaDB 서버에서 schema.sql을 검토한 뒤 실행합니다. 이미 같은 테이블이 있으면 재생성하지 않습니다.
DB 관리자에게 boarddb.board의 SELECT, INSERT 권한을 가진 전용 계정을 준비해 달라고 요청하세요.
root 계정을 앱에 사용하지 마세요. DB 서버의 3306 접근 정책은 실제 Pod 출발지/SNAT 경로에 맞춰 제한해야 합니다.
JSP DB와 그누보드 DB는 별도 계정·DB로 나누세요.

## 2. Tomcat에 전달할 환경변수
DB_URL=jdbc:mariadb://<실제 DB 주소>:3306/boarddb
DB_USER=<게시판 전용 계정>
DB_PASSWORD=<전용 비밀번호>

Kubernetes에서는 Deployment 컨테이너의 env/valueFrom/secretKeyRef 또는 envFrom/secretRef로 주입하세요.
변수 이름은 위 세 개를 정확히 사용해야 합니다. Secret의 실제 값은 Git에 올리지 마세요.
DB가 별도 서버/Pod이면 localhost 사용 금지: localhost는 Tomcat 컨테이너가 속한 Pod 자신입니다.
DB_URL은 MariaDB JDBC 주소를 사용하세요. DB 미설정/장애 시 HTTP 503과 일반 오류만 표시합니다.
환경변수를 바꾼 뒤에는 Tomcat 프로세스/Pod를 재시작해야 합니다.

## 3-A. Docker 이미지
압축을 풀고 Dockerfile이 있는 폴더에서:

docker build -t <DockerHub계정>/jsp-board:v1 .
docker push <DockerHub계정>/jsp-board:v1

기존 Tomcat Deployment에서 image를 위 이미지로 변경하고 환경변수를 연결합니다.
컨테이너 포트는 8080. 기존 Service targetPort가 8080인지 확인하세요.
Deployment/컨테이너 이름·NodePort는 실제 환경을 확인 후 사용합니다. 임의 IP·포트를 지정하지 않았습니다.
Dockerfile은 Tomcat 9/JDK17 계열 태그입니다. 제출·운영 시 검증한 패치 버전/digest로 고정하는 것이 좋습니다.

## 3-B. 기존 Tomcat에 WAR 배포 (Docker 이미지 방식과 택1)
board.war를 Tomcat webapps에 배치하고 DB 환경변수를 Tomcat 프로세스에 전달하면 /board/ 경로로 접근합니다.
루트 배포가 필요하면 기존 ROOT 앱을 백업한 뒤 ROOT.war로 배포합니다. 기존 운영 앱에 덮어쓰지 마세요.
JSP만 복사할 경우 app/ 아래 전체 구조(특히 WEB-INF/jspf·lib)를 보존해야 합니다.

## 4. 동작 확인
1. 목록 → 등록된 글이 없으면 빈 목록 안내.
2. 글쓰기 → 한글 제목·작성자·여러 줄 본문 저장.
3. 목록에 제목·작성자·날짜만 보이고 본문이 없는지 확인.
4. 제목 클릭 → /view.jsp?id=실제번호 에서 본문과 줄바꿈 확인.
5. 제목/본문에 <script>alert(1)</script>를 넣어도 실행되지 않고 글자로 보여야 함.
6. 잘못된 글 번호는 400, 존재하지 않는 정상 번호는 404.
7. Pod 재생성 후에도 DB 글이 남는지 확인. DB 자체의 저장소 영속성은 별도 구성.

## 주의
- 로그인·권한·수정·삭제·첨부·페이지 나누기 없는 내부 실습용 게시판입니다. 인터넷에 그대로 공개하지 마세요.
- 현재 목록은 모든 글을 조회합니다. 글이 많아지면 페이징과 DB 커넥션 풀을 추가하세요.
- CSRF 토큰을 세션에 보관하므로 초기에는 replica=1로 검증하세요. 다중 replica에서는 세션 공유 또는 세션 고정 정책이 필요합니다.
- 원본의 DB 비밀번호는 포함하지 않았습니다. 실제 사용 비밀번호였다면 교체하세요.
- 기본 출력 escaping/PreparedStatement/입력검증/CSRF가 있어도 운영 보안 완성을 의미하지 않습니다.

## 검증 범위
격리된 로컬 Tomcat 9.0.102 + Java 8에서 JSP 4개 실제 컴파일 및 HTTP 테스트 통과.
Tomcat 9.0.102는 로컬 검증에만 사용했으며 배포 이미지로 고정한 것이 아닙니다.
Docker 엔진이 실행 중이 아니어서 Docker 이미지 빌드는 실행하지 못했습니다.
연결 가능한 실제 MariaDB가 없어 INSERT/SELECT 성공, 없는 글 404, 영속성은 미검증입니다.
TEST_RESULTS.txt에 실제 실행 결과를 기록했습니다. DB가 없는 503을 저장/조회 성공이라고 해석하지 마세요.
