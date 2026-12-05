<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import = "java.util.ArrayList" %>
<%@ page import = "java.util.List" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<% 
	ArrayList menuList = (ArrayList)request.getAttribute("menuList");
	
	if(menuList == null){
		menuList = new ArrayList();
	}
%>
<script type="text/javascript">
//<![CDATA[
$(document).ready(function() {
	$(document).on('click', '.menuLvl1', function() {
		var menuCd = $(this).data('menu-cd');
		$('.menuLvl2').hide();
		$('.menuLvl2[data-upper-cd="' + menuCd + '"]').show(500);
	});
	var menuCd0 = '${param.menuCd}';
	if (!!menuCd0) {
		$('.menuLvl2[data-upper-cd="' + menuCd0 + '"]').show(500);
	}
});
//]]>
</script>
<style type="text/css">
.lnb div.list ul li.menuLvl1Li {
	border-bottom: 1px dotted #d4dce0;
	font-size: 12px;
	color: #666;
	margin-left: 20px;
	width: 96%;
}
.lnb div.list ul li .menuLvl1 {
	font-size: 12px;
	font-weight: bold;
	color: #777;
	line-height: 32px;
	cursor: pointer;
}

.lnb div.list ul li .menuLvl2 {
	background-color: #ebf2f8;
	padding: 5px 0px 0px;
}

.lnb div.list ul li .menuLvl2 li {
	margin-left: 10px;
	padding: 0px 0px 5px;
}


</style>
		<!-- /Menu -->
		<div class="lnbWrap" style="width:230px;">
			<div class="lnbcont">
				<div class="private">
					<p></p>
					<ul>
						<li><strong>${ADMIN_SESSION.empNm}</strong>님
						<!-- / <small>${ADMIN_SESSION.empNo}</small> -->
						</li>
						<li class="mt7">${ADMIN_SESSION.brchNm}</li>
					</ul>
				</div>
				<div class="lnbMenu" style="width:200px; min-height: 200px;">
					<div class="title">
						<div class="inner"></div> 
						<h2>
						<c:if test="${menuAutrVO.menuLvl eq '1'}">${menuAutrVO.menuNm}</c:if>
						<c:if test="${menuAutrVO.menuLvl eq '2'}">${parentAutrVO.menuNm}</c:if>
						</h2>
					</div>
					<ul class="lnb">
						<c:set var="depth1" value="" />
						<c:if test="${menuAutrVO.menuLvl eq '1'}"><c:set var="depth1" value="${menuAutrVO.menuCd}" /></c:if>
						<c:if test="${menuAutrVO.menuLvl eq '2'}"><c:set var="depth1" value="${parentAutrVO.menuCd}" /></c:if>
						
						<c:forEach var="vo" items="${menuList}" varStatus="num">
						<c:if test="${vo.upperCd eq depth1 and vo.menuLvl eq '2'}">
						<li><a href="${vo.menuUrl}" title="" class="<c:if test="${vo.menuCd eq menuAutrVO.menuCd}">on</c:if>"><span></span>${vo.menuNm}</a></li>
						
							<c:forEach var="vo1" items="${menuList}" varStatus="num1">
							<c:if test="${vo1.upperCd eq vo.menuCd}">
							<li style="padding-left:10px;"><a href="${vo1.menuUrl}" title="leftMenu1" style="font-weight:normal;" class="<c:if test="${vo1.menuCd eq menuAutrVO.menuCd}">on</c:if>"><label> - </label>${vo1.menuNm}</a></li>
							</c:if>
							</c:forEach>
						</c:if>
						</c:forEach>
						
					</ul>            
				</div>
			</div>
			<div class="btn_fold"></div>
		</div>
		<!-- //LNB Menu -->
