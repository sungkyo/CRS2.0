<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<%//@ include file="/WEB-INF/jsp/include/common_code.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
</head>
<body>
	<!--gnb부분-->			
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>				
	<!--gnb부분//-->
	

	<!-- lnb 부분 -->
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>
	<!-- //lnb 부분 -->

	<!-- /content -->
	<div class="content">
			
		<!-- /topTitle -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- //top title -->
				
		<!----- /subTitle ----->
		<div class="subTitle">
			<ul><li class="txt">사용자권한관리</li></ul>
		</div>
		<!----- //subTitle ----->

		<div class="gridWrap" id="AXGridTarget"></div>
		<div id="printout"></div>		
		
	</div>
	<!-- //content -->


<!--footer부분-->
<jsp:include page="/WEB-INF//jsp/include/common_footer.jsp" flush="true"/>			
<!--footer부분//-->
</body>
</html>