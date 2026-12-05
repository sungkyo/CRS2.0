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




		
		<div class="ctr">
			<dl class="subMain">
				<dt>보고관리&nbsp;&nbsp;<span>Reporting</span></dt>
				<dd>1. FATCA(한미)신고 기준</dd>
				<dd>개인고객은 기존계좌는 5만불 초과(보험 및 연금은 25만불 초과)이며, 신규예금 및 보험계좌는 5만불 초과(기타 계좌는 한도 없음)</dd>
				<dd>법인고객은 기존계좌는 '14.6월말 25만불 초과 및 후속년도 말 100만불 초과, 신규계좌는 모든 계좌</dd><br/>
				<dd>2. CRS(다자간)신고 기준</dd>
				<dd>개인고객은 모든계좌</dd>
				<dd>법인고객은 기존계좌는 '15.12월말 및 후속년도 말 25만불 초과, 신규계좌는 모든 계좌</dd>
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