<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<%@ page import = "egovframework.ionsoft.co.kr.core.ExcelPrint" %>
<% 
String realFileName = "보고고객 영문정보 입력(기업)"; 
ExcelPrint.getCode(response, realFileName);	
%>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>

<style type="text/css">
.xl26
	{mso-style-parent:style0;
	color:white;
	font-weight:700;
	text-align:center;
	border:.5pt solid black;
	background:#C2C2C2;
	mso-pattern:auto none;
	white-space:normal;}
</style>
</head>
<body>
<table border="1" cellspacing="1" cellpadding="5">
	<tr>						
		<th class="xl26">순번</th>
		<th class="xl26">고객번호</th>
		<th class="xl26">계좌번호</th>
		<th class="xl26">국가명</th>
		<th class="xl26">법인명</th>
		<th class="xl26">실사결과구분</th>
		<th class="xl26">영문법인명</th>
		<th class="xl26">영문주소국가</th>
		<th class="xl26">영문주소</th>
		
	</tr>
	<c:choose>
	<c:when test="${empty resultList}">
	<tr>					
		<td colspan="7">등록된 데이터가 없습니다.</td>
	</tr>
	</c:when>
	<c:otherwise>
		<c:forEach var="resultList" items="${resultList}">				
	<tr>
		<td>${resultList.rn}</td>
		<td>${resultList.cust_no}</td>
		<td>${resultList.ac_no}</td>
		<td>${resultList.cntry_nm}</td>
		<td>${resultList.cust_nm}</td>
		<td>${resultList.rpt_obj_nm}</td>
		<td>${resultList.cust_eng_nm}</td>
		<td>${resultList.osa_adr_cntry_nm}</td>
		<td>${resultList.osa_adr}</td>
		
	</tr>
		</c:forEach>
	</c:otherwise>	
	</c:choose>				
</table>
</body>
</html>