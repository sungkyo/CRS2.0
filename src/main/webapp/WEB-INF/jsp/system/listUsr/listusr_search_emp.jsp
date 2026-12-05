<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<script type="text/javascript">
//<![CDATA[
$(document).ready(function() {
	grid00 = createGrid00();
	if($('#empNo1').val() != '') loadGrid00(1, $('#empNo1').val(), $('#empNm1').val());
	
	$(document).on('keydown', '.searchEmp', function(e) {
		if (e.keyCode == 13) {
			goSearch();
		}
	});
});

var grid00;

function createGrid00() {
	var colGroup = [
		{key:"empNo", label:"사원번호", width:"80",
       		formatter: function(){
				//링크팝업일때 파란색 
				return '<font color="blue">'+this.item.empNo+'</font>';
			}
		},
		{key:"empNm", label:"사원명", width:"80",
       		formatter: function(){
				//링크팝업일때 파란색 
				return '<font color="blue">'+this.item.empNm+'</font>';
			}
		},
		{key:"brchNm", label:"지점명", width:"150"},
		{key:"hdpNo", label:"핸드폰", width:"150"},
	];
	
	var axConfig = {
		targetID: 'AXGridTarget'
		, colGroup: colGroup
		, height: '400'
		, sort: true
		, page: {
            display: false,
            paging: false,
            status:{formatter: null}
        }
        , body: {
        	onclick: function(e) {
				opener.setEmpno(this.item.empNo, this.item.empNm, this.item.brchCd, this.item.empStat, this.item.hdpNo);    
				self.close();
        	}
        	, onscrollend: function(e) {
        		//console.log(e, this);
        	}
        }
	};
	var grid = createGrid(axConfig);
	return grid;
}

function loadGrid00(pageNo, empNo, empNm) {
	var param = {empNo:empNo, empNm:empNm, pageNo:pageNo};
	$.ajax({
		url: '/system/listUsr/search_emp_data.do'
		, type: 'post'
		, data: param
		, success: function(gridData) {
			grid00.page.pageNo = pageNo;
			grid00.setData(gridData);
		}
	});
}

function goSearch() {
	var empNo = $('#empNo1').val();
	var empNm = $('#empNm1').val();

	if (empNo == '' && empNm == '') {
		alert('사원번호 또는 사원명을 입력하세요.');
		return;
	}
	
	loadGrid00(1, empNo, empNm);
}

//]]>
</script>
</head>

<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">사원 검색
		</div>
		<div class="popCont">
		
		
			<form name="listForm" id="listForm" method="post" action="/system/listUsr/search_emp_data.do">
			
			<div class="searchWrap" style="min-width:400px;">
				<table>
					<tr>
					 <td>
						<table>
							<tr>
							<th class="condition">사원번호</th>
							<td>
								<input type="text" name=empNo1" id="empNo1" value="${param.empNo}" class="AXInput W100 searchEmp" />
							</td>
							<th class="condition">사원명</th>
							<td>
								<input type="text" name="empNm1" id="empNm1" value="" class="AXInput W100 searchEmp" />
							</td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Green" type="button" id="btn_search" onclick="goSearch();"><spring:message code='button.search' /></button>
					 </td>
					 </tr>
				 </table>
			</div>
			</form>
			
			<!----- /subTitle ----->
			<div class="subTitle">
				<ul>				
				</ul>
			</div>
			<!----- //subTitle ----->
			
			<div class="gridWrap" id="AXGridTarget"></div>
			<!--
			<div style="overflow-y: scroll; height: 320px;">
			</div>
			-->
			<div id="printout"></div>

		</div>
	</div>
	<!-- //popup -->

</body>
</html>