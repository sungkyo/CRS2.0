<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common_samples.jsp" %>
<!DOCTYPE html>
<html>
<head>
	<title><%=sulutionOwnerName%> FATCA</title>
	<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">  
	<meta http-equiv="X-UA-Compatible" content="IE=Edge">
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>

</head>

<body>
<!-- /Header -->
<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>
<!-- //END Header -->

<!-- lnb 부분 -->
<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>		
<!-- //lnb 부분 -->


<!-- /container -->
<div id="mainContent">
	<div class="" style="margin-top: 50px;">
		<div>
			<h3>AXGrid 샘플</h3>
			<p></p>
		</div>
		
		<div style="clear: both;">
			<div id="AXGridTarget" style="height:300px;"></div>
		</div>
	</div>


	<!-- /visual -->
	<div class="visual">
		<p>현 시스템은 FATCA 업무와 관련되어 인가된 사용자에 한해 사용할 수 있습니다.<br />비 인가자의 불법적인 접근시도는 보안업무취급규정 또는 관련 국내법에 의해 처벌받을 수 있습니다.</p>		
	</div><!-- //visual -->
	
</div><!-- //container -->  

<!--footer부분-->			
<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
<!--footer부분//-->

</body>
</html>