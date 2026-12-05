<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import = "egovframework.ionsoft.co.kr.core.EgovProperties" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<script type="text/javascript" src="/script/jquery-1.11.3.min.js"></script>
<script>
var data = <c:out value="${result}" escapeXml="false" />;
var callbackFunc = '${param.callbackFunc}';

$(document).ready(function() {
	if (data.isError == 'Y') {
		alert(data.message);
		return;
	}
	
	if (typeof(eval('parent.' + callbackFunc)) == 'function') {
		var cb = eval('parent.' + callbackFunc);
		cb(data);
	}
});
</script>

</head>
<body>

</body>
</html>