<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<!-- Resource 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
	
	<!-- Page Script 영역 -->
	<script type="text/javascript">

		//전역에서 객체 정의
		var _GRID1 = null;
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");	
			
			//숫자만 입력
	    	$("#s_emp_no").on("keyup keydown", function(e) {
	    		var s_emp_no = ($(this).val()).replace(/[^0-9]/gi, "").left(15);
	    		$(this).val(s_emp_no);
	    	});
			

			//엔터키 처리
			$("#s_emp_no, #s_emp_nm").on('keydown', function(e) {
				if (e.keyCode == 13) {
					whenSubmit(1);
				}
			});
			
			//그리드생성
			_GRID1 = createGrid1();
			
			//초기데이타 로드
			whenSubmit(1);
			
		});
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:"tno", label:"순번", width:"40", align:"center", display:true} 
				,{key:"emp_no", label:"사원번호", width:"80", align:"center"} 
				,{key:'emp_nm', label:'사원명', width:'120',align:'left'}
				/**
				,{key:'emp_nm', label:'사원명', width:'120',align:'left',
		       		formatter: function(){
		       			//이벤트연결
						return '<font color="blue" onclick="selectEmp(\''+this.item.emp_no+'\', \''+this.item.emp_nm+'\', \''+this.item.brch_cd+'\', \''+this.item.brch_nm+'\');">'+this.item.emp_nm+'</font>';
		       		}
				}
				*/
				,{key:"brch_cd", label:"지점코드", width:"100", align:"center"} 
				,{key:'brch_nm', label:'지점명', width:'120', align:'center'}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '400'			//높이지정
				, body: {
					onclick: function(){
						selectEmp(this.item.emp_no, this.item.emp_nm, this.item.brch_cd, this.item.brch_nm);
					}
				}
				, page: {				//페이지 정의(페이지 미사용시 삭제)
					display: true,
					paging: true,
					status:{formatter: null},
					onchange: function (pageNum){
						//그리드 페이징 처리
						//console.log("page.onchange", pageNum);
						whenSubmit(pageNum);
					}
				}
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}

	
		//조회
		function whenSubmit(pageNum){
			
			//페이지지정 (페이지 미사용시 생략가능)
			_GRID1.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRID1.page.pageSize = 20;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum);
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/mng/common/searchEmplistData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});
		}
		
		//사원지정 
		function selectEmp(emp_no, emp_nm, brch_cd, brch_nm){
			
			//부모창 호출
			opener.goSelectTargetEmp(emp_no, emp_nm, brch_cd, brch_nm);
			window.close();
		}
	
		
		
		
	</script>
</head>
<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">고객조회</div>
		<div class="popCont">
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
			
			
			
			
			<form name="form1" id="form1" method="post" action="/mng/common/search_emp_page.do">
				<input type="hidden" name="pageNum" id="pageNum" value="" />
				<div class="searchWrap" style="min-width:400px;">
					<table class="w100">
						<tr>
							 <td>
								<table>
									<tr>
								        <th>할당지점</th>
										<td>
											<fc:brch id="s_brch_cd" name="s_brch_cd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
										</td>	
										<th>사원번호</th>
										<td>
											<input type="text" name="s_emp_no" id="s_emp_no" value="${rmap.param.s_emp_no }" class="AXInput W90 search" />
										</td>									
										<th>사원명</th>
										<td>
											<input type="text" name="s_emp_nm" id="s_emp_nm" value="${rmap.param.s_emp_nm }" class="AXInput W150 search" />
										</td>
									</tr>
								</table>
							 </td>
							 <td class="middleRight">
							 	<button class="AXButton Blue" type="button" onclick="whenSubmit(1);return false;">검색</button>
							 </td>
						 </tr>
					 </table>
				</div>
			</form>


			<!-- 단락 간격 -->
			<div class="mt20"></div>

			<!-- 그리드 영역 -->
			<div  style="clear:both;"></div>
			<div id="_GRID1" class="gridWrap" style="clear:both;"></div>

			
			<!-- //Coding Area End -->
			<!-- ############################################################ -->
		</div>
	</div>
	<!-- //popup -->

</body>
</html>