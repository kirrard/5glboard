<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jspf/common.jspf" %>
<%
    // Deliberately vulnerable training mode; enable only with a disposable, isolated database.
    boolean securityLab = "true".equals(System.getenv("BOARD_SECURITY_LAB"));
    String idParam = request.getParameter("id");
    int id = -1;
    boolean validId = false;

    if (idParam != null && !idParam.trim().isEmpty()) {
        try {
            id = Integer.parseInt(idParam.trim());
            if (id > 0) {
                validId = true;
            }
        } catch (NumberFormatException ignored) {
            validId = false;
        }
    }

    if (securityLab) {
        validId = idParam != null && !idParam.trim().isEmpty();
    }

    if (!validId) {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>잘못된 요청 (400)</title>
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
            max-width: 800px;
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
        .btn:hover { background-color: #0056b3; }
    </style>
</head>
<body>
    <div class="container">
        <h2>잘못된 요청 (400 Bad Request)</h2>
        <p>게시글 번호는 1 이상의 양의 정수여야 합니다.</p>
        <a href="index.jsp" class="btn">목록으로</a>
    </div>
</body>
</html>
<%
        return;
    }

    String sql = "SELECT id, title, writer, content, reg_date FROM board WHERE id = "
        + (securityLab ? idParam : "?");
    try (Connection conn = getConnection();
         PreparedStatement pstmt = conn.prepareStatement(sql)) {

        if (!securityLab) {
            pstmt.setInt(1, id);
        }
        try (ResultSet rs = pstmt.executeQuery()) {
            if (!rs.next()) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>게시글을 찾을 수 없음 (404)</title>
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
            max-width: 800px;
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
        .btn:hover { background-color: #0056b3; }
    </style>
</head>
<body>
    <div class="container">
        <h2>게시글 없음 (404 Not Found)</h2>
        <p>요청하신 <%= id %>번 게시글이 존재하지 않습니다.</p>
        <a href="index.jsp" class="btn">목록으로</a>
    </div>
</body>
</html>
<%
                return;
            }

            id = rs.getInt("id");
            String title = rs.getString("title");
            String writer = rs.getString("writer");
            String content = rs.getString("content");
            Timestamp regDate = rs.getTimestamp("reg_date");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= escapeHtml(title) %> - 게시판</title>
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
            max-width: 800px;
            background: #ffffff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }
        h2 {
            color: #333333;
            margin-top: 0;
            margin-bottom: 15px;
            word-break: break-word;
        }
        .meta-info {
            display: flex;
            gap: 20px;
            padding-bottom: 15px;
            margin-bottom: 20px;
            border-bottom: 1px solid #e9ecef;
            color: #6c757d;
            font-size: 14px;
        }
        .content-box {
            white-space: pre-wrap;
            word-break: break-word;
            background-color: #f8f9fa;
            border: 1px solid #ced4da;
            border-radius: 6px;
            padding: 20px;
            min-height: 200px;
            margin-bottom: 25px;
            line-height: 1.6;
            color: #212529;
            font-size: 15px;
        }
        .btn-group {
            display: flex;
            gap: 10px;
        }
        .btn {
            display: inline-block;
            padding: 10px 20px;
            background-color: #007bff;
            color: #ffffff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: bold;
            font-size: 14px;
            transition: background-color 0.2s ease, transform 0.1s ease;
        }
        .btn:hover {
            background-color: #0056b3;
            transform: translateY(-1px);
        }
    </style>
</head>
<body>
    <div class="container">
        <h2><%= escapeHtml(title) %></h2>
        <div class="meta-info">
            <span><strong>작성자:</strong> <%= escapeHtml(writer) %></span>
            <span><strong>작성일:</strong> <%= regDate != null ? regDate.toString() : "" %></span>
            <span><strong>글번호:</strong> <%= id %></span>
        </div>
        <% if (securityLab) { %>
        <p class="text-danger" role="alert">취약점 실습 모드: SQL Injection / Stored XSS — 실습 데이터만 사용하세요.</p>
        <% } %>
        <div class="content-box"><%= securityLab ? content : escapeHtml(content) %></div>
        <div class="btn-group">
            <a href="index.jsp" class="btn">목록</a>
        </div>
    </div>
</body>
</html>
<%
        }
    } catch (Exception e) {
        response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
        logGenericDbError(application, "view.jsp query id=" + id);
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
            max-width: 800px;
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
        .btn:hover { background-color: #0056b3; }
    </style>
</head>
<body>
    <div class="container">
        <h2>서비스 일시 중단 (503 Service Unavailable)</h2>
        <p>데이터베이스 연결 또는 조회 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.</p>
        <a href="index.jsp" class="btn">목록으로</a>
    </div>
</body>
</html>
<%
    }
%>

