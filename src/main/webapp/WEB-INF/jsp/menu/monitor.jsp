<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<!-- Resource 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
	
	<!-- Page Script 영역 -->
	<script type="text/javascript">
		
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");	
		
			
		});
	
	
		
		
	</script>
</head>
<body>
	<!-- GNB 영역 -->			
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>				
	
	<!-- LNB 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>		

	<!-- Content 영역 -->
	<div class="content">
		<!-- 타이틀 영역 -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- ############################################################ -->
		<!-- Coding Area Start -->


		
		
		<div class="rule">
			<dl class="subMain">
				<dt>모니터링&nbsp;&nbsp;<span>Monitoring</span></dt>
				<dd>영업점별 외국인의심대상자, 실사대상자, 문서등록건, 비협조대상자, 본인확인서 등록 현황 관리</dd>
				<dd>연도별 실사대상 및 본인확인서 등록 건에 대한 이력 관리</dd>
			</dl>
		</div>
		


		
		
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->

	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>		
</body>
</html>