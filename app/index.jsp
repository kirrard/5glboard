<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jspf/common.jspf" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Rocky 10 Java 게시판</title>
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
            margin-bottom: 20px;
        }
        .header-action {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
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
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }
        th, td {
            padding: 12px 15px;
            text-align: left;
            border-bottom: 1px solid #e9ecef;
        }
        th {
            background-color: #f8f9fa;
            color: #495057;
            font-weight: 600;
        }
        tr:hover {
            background-color: #f1f3f5;
        }
        a.title-link {
            color: #007bff;
            text-decoration: none;
            font-weight: 500;
        }
        a.title-link:hover {
            text-decoration: underline;
        }
        .text-center {
            text-align: center;
        }
        .text-muted {
            color: #6c757d;
        }
        .text-danger {
            color: #dc3545;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header-action">
            <h2>게시글 목록</h2>
            <a href="write.jsp" class="btn">글쓰기</a>
        </div>
        <table>
            <thead>
                <tr>
                    <th style="width: 10%;">번호</th>
                    <th style="width: 50%;">제목</th>
                    <th style="width: 20%;">작성자</th>
                    <th style="width: 20%;">작성일</th>
                </tr>
            </thead>
            <tbody>
                <%
                    boolean hasRows = false;
                    try (Connection conn = getConnection();
                         PreparedStatement pstmt = conn.prepareStatement("SELECT id, title, writer, reg_date FROM board ORDER BY id DESC");
                         ResultSet rs = pstmt.executeQuery()) {

                        while(rs.next()) {
                            hasRows = true;
                            int id = rs.getInt("id");
                            String title = rs.getString("title");
                            String writer = rs.getString("writer");
                            Timestamp regDate = rs.getTimestamp("reg_date");
                %>
                <tr>
                    <td><%= id %></td>
                    <td><a href="view.jsp?id=<%= id %>" class="title-link"><%= escapeHtml(title) %></a></td>
                    <td><%= escapeHtml(writer) %></td>
                    <td><%= regDate != null ? regDate.toString() : "" %></td>
                </tr>
                <%
                        }
                        if (!hasRows) {
                %>
                <tr>
                    <td colspan="4" class="text-center text-muted" style="padding: 30px;">등록된 게시글이 없습니다.</td>
                </tr>
                <%
                        }
                    } catch (Exception e) {
                        response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
                        logGenericDbError(application, "index.jsp query");
                %>
                <tr>
                    <td colspan="4" class="text-center text-danger" style="padding: 30px;">데이터베이스 서비스에 연결할 수 없습니다. 잠시 후 다시 시도해 주세요. (503 Service Unavailable)</td>
                </tr>
                <%
                    }
                %>
            </tbody>
        </table>
    </div>
</body>
</html>
