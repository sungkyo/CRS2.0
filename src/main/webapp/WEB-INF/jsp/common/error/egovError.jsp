<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<title>ionsoft FATCA & CRS 통합시스템</title>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %> 
</head>
<body>
<%	
	// BKBK 보안 관계로 나중에 지워야 함 
    Throwable ex = (Throwable)request.getAttribute("exception");
    ex.printStackTrace();
 %>	
 <%=ex%>
	<div class="content">
		<div class="error">
			<ul>
				<li>Information - <span>Error</span></li>
				<li class="mt30">작업도중 에러가 발생 되었습니다.</li>
				<li class="mt30">아래 첫화면 바로 가기 버튼을 클릭 후 이동하여 이용해 주시기<br/>바랍니다.</li>
				<li class="mt50"><strong>문의처</strong></li>
				<li class="mt10">자금세탁방지 시스템관리자</li>
				<li class="mt30"><a href="/" class="btn large green">이전단계</a></li>
			</ul>
		</div>
	</div>
</body>
</html>
