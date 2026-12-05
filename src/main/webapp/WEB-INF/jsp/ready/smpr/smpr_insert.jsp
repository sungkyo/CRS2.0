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
		var _GRIDPOP1 = null;
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");	

			//숫자만 입력
	    	$("#s_cust_no").on("keyup keydown", function(e) {
	    		var s_cust_no = ($(this).val()).replace(/[^0-9]/gi, "").left(15);
	    		$(this).val(s_cust_no);
	    	});
			
			//그리드생성
			_GRIDPOP1 = createGrid1();
			
		});
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:'status', width:'30', align:'center', formatter:"checkbox", formatterLabel:""}
				,{key:"cust_knd_nm", label:"개인법인구분", width:"100", align:"center"} 
				,{key:"mg_brch_nm", label:"관리지점", width:"80", align:"center"} 
				,{key:"cust_no", label:"고객번호", width:"100", align:"center", display:false} 
				,{key:'cust_nm', label:'고객명', width:'120',align:'center'}
				,{key:"cntry_cd_nm", label:"국가명", width:"100", align:"center"} 
				,{key:'cntry_cd', label:'국적코드', width:'100', align:'center'}
				,{key:'cntry_knd_nm', label:'외국인구분코드', width:'100', align:'center'}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRIDPOP1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '400'			//높이지정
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
			_GRIDPOP1.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRIDPOP1.page.pageSize = 20;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum);
			
			//그리드 데이타 로드
			_GRIDPOP1.setList({        		
				ajaxUrl:"/ready/smpr/target/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});
		}
		
		
		//동일인기본 등록
		function whenInsert(){
			
			var row_cnt = _GRIDPOP1.getCheckedList(0).length;
			if(row_cnt < 1){
				alert("등록 대상이 없습니다!");
				return;
			}
			
			if(confirm("동일인으로 등록 하시겠습니까?")){

				//한글전달 위해 인코딩(필수)
				var update_data = Object.toJSON(_GRIDPOP1.getCheckedList(0)).enc();
				$("#update_data").val(update_data);
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/smpr/insertExecute.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					$("#update_data").val("");
	    					
	    					
	    					//부모창 새로고침(현재페이지 새로고침)
	    					parent.whenSubmit();
	    					
	    					//모달닫기
	    					parent._MODAL1.close();
	    				}else{
	    					//실패
	    					alert(result.resultMsg);
	    				}
	            	}
	            });
	            $("#form1").submit();
			}
		}
		
	</script>
</head>
<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">동일인 등록</div>
		<div class="popCont">
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
			
			
			
			
			<form name="form1" id="form1" method="post" action="/ready/smpr/insert.do">
				<input type="hidden" name="s_tab_cust_knd" id="s_tab_cust_knd" value="${rmap.param.s_tab_cust_knd }" />
				<input type="hidden" name="pageNum" id="pageNum" value="" />
				<input type="hidden" name="update_data" id="update_data" value="" />

				<div class="searchWrap" style="min-width:400px;">
					<table class="w100">
						<tr>
							 <td>
								<table>
									<tr>
										<!-- <th>고객번호</th> -->
										<td>
											<input type="text" name="s_cust_no" id="s_cust_no" value="" class="AXInput W90 search" hidden="true"/>
										</td>									
										<th>고객명</th>
										<td>
											<input type="text" name="s_cust_nm" id="s_cust_nm" value="" class="AXInput W150 search" />
										</td>
									</tr>
								</table>
							 </td>
							 <td class="middleRight">
							 	<button class="AXButton Blue" type="button" onclick="whenSubmit(1);return false;">검색</button>
							 	<button class="AXButton Blue" type="button" onclick="whenInsert();return false;">동일인등록</button>
							 </td>
						 </tr>
					 </table>
				</div>
			</form>


			<!-- 단락 간격 -->
			<div class="mt20"></div>
			
			
			<!-- 그리드 영역 -->
			<div  style="clear:both;"></div>
			<div id="_GRIDPOP1" class="gridWrap" style="clear:both;"></div>

			
			<!-- //Coding Area End -->
			<!-- ############################################################ -->
		</div>
	</div>
	<!-- //popup -->

</body>
</html>