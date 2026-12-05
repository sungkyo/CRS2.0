<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html>
<html>
<head>
<title><%=sulutionOwnerName%> FATCA & CRS 통합관리 시스템</title>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">  
<meta http-equiv="X-UA-Compatible" content="IE=Edge">
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<script>
var MESSAGE = "${message}";
$(document).ready(function() {
	if (MESSAGE != "") {
		alert(MESSAGE);
	}
});


function goLogin() {
	if ($('#empNo').val() == '') {
		alert('사용자 사번을 입력해 주세요.');
		$('#empNo').focus();
		return;
	}
	if ($('#loginPwd').val() == '') {
		alert('비밀번호를 입력해 주세요.');
		$('#loginPwd').focus();
		return;
	}
	
	$('#form1').attr('action', '/login.do');
	$('#form1').submit();
}
</script>
<style type="text/css">
.testIdLi {
	color: #00f;
	cursor: pointer;
}
</style>
</head>

<body>
<form id="form1" name="form1" method="post">   
	<div class="login_wrap">
		<ul class="login_form">		
			<li><input type="text" name="empNo" id="empNo" placeholder="사용자사번" style="width:170px;margin-top:10px" value="0402603" /></li>
			<li><input type="password" name="loginPwd" id="loginPwd" placeholder="비밀번호" style="width:170px;" value="1q2w3e4r" /></li>
			<li>&nbsp;</li>
			<li class="btn" onclick="goLogin();"><button><img src="/images/common/login_btn.png" alt="로그인" /></button></li>
		</ul>
		<ul class="login_desc">
			<li>아이디 : 사번</li>
			<li>초기비밀번호는 OOO입니다.</li>
		</ul>
	</div>
	<div class="login_copy">Copyright(C) HMC INVESTMENT SECURITIES Co.,Ltd</div>
</form>
</body>
</html>