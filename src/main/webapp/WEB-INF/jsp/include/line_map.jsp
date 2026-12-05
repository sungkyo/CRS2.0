<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
		<div class="topTitle">
			<h3>${menuAutrVO.menuNm}</h3>
			<ul>
				<c:if test="${menuAutrVO.menuLvl eq '1'}">
				<li class="home">HOME</li><li>${menuAutrVO.menuNm}</li>
				</c:if>
				<c:if test="${menuAutrVO.menuLvl eq '2'}">
				<li class="home">HOME</li><li>${parentAutrVO.menuNm}</li><li>${menuAutrVO.menuNm}</li>
				</c:if>
				<c:if test="${menuAutrVO.menuLvl eq '3'}">
				<li class="home">HOME</li><li>${parentAutrVO.menuNm}</li><li>${menuAutrVO.menuNm}</li>
				</c:if>
			</ul>                
		</div>
