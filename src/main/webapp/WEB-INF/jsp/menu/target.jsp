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


		
		<div class="report">
			<dl class="subMain">
				<dt>실사관리</dt>
				<dd>실사 실시 이전에 외국인의심 대상자를 추출하여, 실사대상여부 및 본인확인서 관리하는 메뉴입니다.</dd>
				<dd>외국인의심대상자관리는 전산상으로 추출된 외국인의심대상자와 동일인 의심대상자의 실사 대상자를 지정 및 동일인을 관리합니다.</dd>
				<dd>실사대상관리와 개인문서결과 등록에서 문서실사결과 등록 및 관리자질의를 등록과 개인 또는 법인 본인본인서 등록 및 관리를 합니다.</dd>
				<dd>비협조대상관리에서 비협조대상으로 지정된 고객에 대해서 관리 및 SMS발송 또는 메일발송 할 수 있으며, 각각 건수 및 이력 관리합니다.</dd>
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