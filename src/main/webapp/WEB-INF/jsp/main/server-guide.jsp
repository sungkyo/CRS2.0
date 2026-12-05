<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
</head>
<body>
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>

	<div class="content">
		<div class="topTitle">
			<h3>Tomcat &#49436;&#48260; &#50504;&#45236;</h3>
			<ul><li class="home">HOME</li><li>Tomcat &#49436;&#48260; &#50504;&#45236;</li></ul>
		</div>

		<p>
			&#51060;&#32;&#54868;&#47732;&#51060;&#32;&#50676;&#47532;&#47732;&#32;&#54788;&#51116;&#32;&#50937;&#32;&#50528;&#54540;&#47532;&#52992;&#51060;&#49496;&#51060;&#32;&#50868;&#50689;&#32;&#51473;&#51077;&#45768;&#45796;&#46;
		</p>
		<table class="tableWrap">
			<tbody>
				<tr>
					<th>&#49436;&#48260; &#54872;&#44221;</th>
					<td>Spring Boot embedded Tomcat</td>
				</tr>
				<tr>
					<th>&#49436;&#48708;&#49828; &#54252;&#53944;</th>
					<td>${serverPort}</td>
				</tr>
				<tr>
					<th>Windows &#49892;&#54665; &#48169;&#48277;</th>
					<td>Project root directory terminal: <code>mvn spring-boot:run</code></td>
				</tr>
				<tr>
					<th>JAR &#49892;&#54665;</th>
					<td><code>java -jar target\CRS2.0-1.0.0.jar</code></td>
				</tr>
				<tr>
					<th>&#51333;&#47308; &#48169;&#48277;</th>
					<td>Terminal running the server: press <code>Ctrl+C</code>.</td>
				</tr>
			</tbody>
		</table>
		<p>
			&#48652;&#46972;&#50864;&#51200;&#32;&#48372;&#50504;&#32;&#51228;&#50557;&#51004;&#47196;&#32;&#50937;&#32;&#47700;&#45684;&#50640;&#49436;&#32;&#49436;&#48260;&#47484;&#32;&#51649;&#51217;&#32;&#49892;&#54665;&#54616;&#51648;&#32;&#50506;&#49845;&#45768;&#45796;&#46;
		</p>
	</div>

	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>
</body>
</html>
