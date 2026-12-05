<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

    <div id="header">
        <div class="tnb">
            <ul>
                <li><a href="/mng/main/main.do">홈으로</a></li>
                <!-- <li class="line"></li>
                <li><a href="/logout.do">로그아웃</a></li> -->
            </ul>    	
        </div>
        <div class="gnb">
            <h1 style="padding-left:44px;"><a href="/mng/main/main.do"><img src="/images/aml_lg_logo.gif" alt="<%=sulutionOwnerName%> FATCA" style="margin-top:-4px;"/></a></h1>
            <div class="menu" style="margin-left: 230px;">
                <div class="inner"></div>
                <ul>
                <c:set var="showMonitorBtn" value="hidden" />
                <c:set var="showTargetBtn" value="hidden" />
                <c:choose>
                	<c:when test="${!empty menuList}">
                	
                		<c:forEach var="menuAutrVO" items="${menuList}" varStatus="num">
							<c:if test="${menuAutrVO.menuLvl eq '1'}">
								<li><a href="${menuAutrVO.menuUrl}?menuCd=${menuAutrVO.menuCd}" >${menuAutrVO.menuNm}</a></li>
							</c:if>
							<c:if test="${menuAutrVO.menuCd eq 'MENU_02'}">	<!-- 실사관리 메뉴 권한이 있을 경우만 메인의 [실사모니터링조회] 버튼을 보여준다. -->
								<c:set var="showTargetBtn" value="show" />
							</c:if>
							<c:if test="${menuAutrVO.menuCd eq 'MENU_03'}">	<!-- 모니터링 메뉴 권한이 있을 경우만 메인의 [실사모니터링조회] 버튼을 보여준다. -->
								<c:set var="showMonitorBtn" value="show" />
							</c:if>
                		</c:forEach>
                	</c:when>
                </c:choose>                  
                </ul>
            </div>
        </div>
    </div>
<script type="text/javascript">
//<![CDATA[
	$(document).ready(function(){
		if ( "Y" != "${menuAutrVO.wrYn}" ) {
			$(".btnWr").hide();
		}
	});
//]]>
</script>