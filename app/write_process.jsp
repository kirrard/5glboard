<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jspf/common.jspf" %>
<%
    request.setCharacterEncoding("UTF-8");

    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.setStatus(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>요청 오류 (405)</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f6f9;
            margin: 0;
            padding: 40px;
            display: flex;
            justify-content: center;
        }
        .container {
            width: 100%;
            max-width: 600px;
            background: #ffffff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }
        h2 { color: #dc3545; margin-top: 0; margin-bottom: 20px; }
        p { color: #495057; font-size: 15px; line-height: 1.6; }
        .btn {
            display: inline-block;
            margin-top: 20px;
            padding: 10px 20px;
            background-color: #007bff;
            color: #ffffff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: bold;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>잘못된 요청 방식 (405 Method Not Allowed)</h2>
        <p>게시글 저장은 POST 요청만 허용됩니다.</p>
        <a href="index.jsp" class="btn">목록으로</a>
    </div>
</body>
</html>
<%
        return;
    }

    String csrfToken = request.getParameter("csrf_token");
    if (!verifyCsrfToken(session, csrfToken)) {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>보안 오류 (403)</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f6f9;
            margin: 0;
            padding: 40px;
            display: flex;
            justify-content: center;
        }
        .container {
            width: 100%;
            max-width: 600px;
            background: #ffffff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }
        h2 { color: #dc3545; margin-top: 0; margin-bottom: 20px; }
        p { color: #495057; font-size: 15px; line-height: 1.6; }
        .btn {
            display: inline-block;
            margin-top: 20px;
            padding: 10px 20px;
            background-color: #007bff;
            color: #ffffff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: bold;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>유효하지 않은 요청 (403 Forbidden)</h2>
        <p>CSRF 토큰이 유효하지 않거나 만료되었습니다. 다시 시도해 주세요.</p>
        <a href="write.jsp" class="btn">글쓰기로 돌아가기</a>
    </div>
</body>
</html>
<%
        return;
    }

    String title = request.getParameter("title");
    String writer = request.getParameter("writer");
    String content = request.getParameter("content");

    String validationError = null;

    if (title == null || title.trim().isEmpty()) {
        validationError = "제목을 입력해 주세요. (공백 불가)";
    } else if (writer == null || writer.trim().isEmpty()) {
        validationError = "작성자를 입력해 주세요. (공백 불가)";
    } else if (content == null || content.trim().isEmpty()) {
        validationError = "내용을 입력해 주세요. (공백 불가)";
    } else {
        int titleCodePoints = title.codePointCount(0, title.length());
        int writerCodePoints = writer.codePointCount(0, writer.length());
        byte[] contentUtf8Bytes = content.getBytes(StandardCharsets.UTF_8);

        if (titleCodePoints > 200) {
            validationError = "제목은 최대 200자(유니코드 코드포인트 기준)까지 입력 가능합니다. (현재: " + titleCodePoints + "자)";
        } else if (writerCodePoints > 50) {
            validationError = "작성자는 최대 50자(유니코드 코드포인트 기준)까지 입력 가능합니다. (현재: " + writerCodePoints + "자)";
        } else if (contentUtf8Bytes.length > 65535) {
            validationError = "내용은 최대 65,535 UTF-8 바이트까지 입력 가능합니다. (현재: " + contentUtf8Bytes.length + "바이트)";
        }
    }

    if (validationError != null) {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>입력값 오류 (400)</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f6f9;
            margin: 0;
            padding: 40px;
            display: flex;
            justify-content: center;
        }
        .container {
            width: 100%;
            max-width: 600px;
            background: #ffffff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }
        h2 { color: #dc3545; margin-top: 0; margin-bottom: 20px; }
        p { color: #495057; font-size: 15px; line-height: 1.6; }
        .btn {
            display: inline-block;
            margin-top: 20px;
            padding: 10px 20px;
            background-color: #007bff;
            color: #ffffff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: bold;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>입력값 오류 (400 Bad Request)</h2>
        <p><%= escapeHtml(validationError) %></p>
        <a href="javascript:history.back();" class="btn">다시 입력하기</a>
    </div>
</body>
</html>
<%
        return;
    }

    String sql = "INSERT INTO board (title, writer, content) VALUES (?, ?, ?)";
    try (Connection conn = getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {

        pstmt.setString(1, title);
        pstmt.setString(2, writer);
        pstmt.setString(3, content);

        pstmt.executeUpdate();

        response.sendRedirect("index.jsp");
        return;
    } catch (Exception e) {
        response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
        logGenericDbError(application, "insert post in write_process.jsp");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>서버 오류 (503)</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f6f9;
            margin: 0;
            padding: 40px;
            display: flex;
            justify-content: center;
        }
        .container {
            width: 100%;
            max-width: 600px;
            background: #ffffff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }
        h2 { color: #dc3545; margin-top: 0; margin-bottom: 20px; }
        p { color: #495057; font-size: 15px; line-height: 1.6; }
        .btn {
            display: inline-block;
            margin-top: 20px;
            padding: 10px 20px;
            background-color: #007bff;
            color: #ffffff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: bold;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>서비스 일시 중단 (503 Service Unavailable)</h2>
        <p>게시글 저장 중 데이터베이스 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.</p>
        <a href="index.jsp" class="btn">목록으로</a>
    </div>
</body>
</html>
<%
    }
%>
