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
	    	$("#s_cust_no").on("keyup keydown", function(e) {
	    		var s_cust_no = ($(this).val()).replace(/[^0-9]/gi, "").left(15);
	    		$(this).val(s_cust_no);
	    	});
            $("#s_ac_no").on("keyup keydown", function(e) {
                var s_ac_no = ($(this).val()).replace(/[^0-9]/gi, "").left(15);
                $(this).val(s_ac_no);
            });
			

			//엔터키 처리
			$("#s_cust_no, #s_ac_no, #s_cust_nm").on('keydown', function(e) {
				if (e.keyCode == 13) {
					whenSubmit(1);
				}
			});
			
			//그리드생성
			_GRID1 = createGrid1();
			
			//초기데이타 로드
			//whenSubmit(1);
			
		});
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:"tno", label:"순번", width:"40", align:"center", display:true} 
				,{key:"cust_knd_nm", label:"개인법인구분", width:"100", align:"center"} 
				,{key:"mg_brch_nm", label:"관리지점", width:"80", align:"center"} 
				,{key:"cust_no", label:"고객번호", width:"100", align:"center", display:true}
				,{key:'cust_nm', label:'고객명', width:'120',align:'left',
		       		formatter: function(){
		       			return '<font color="blue" onclick="selectCust(\''+this.item.cust_no+'\', \''+this.item.ac_no+'\', \''+this.item.cust_nm+'\');">'+this.item.cust_nm+'</font>';
		       		}
				}
				,{key:"ac_no", label:"계좌번호", width:"100", align:"center"} 
				,{key:"cntry_cd_nm", label:"국가명", width:"100", align:"center"} 
				,{key:'cntry_cd', label:'국적코드', width:'100', align:'center'}
				,{key:'cntry_knd_nm', label:'외국인구분코드', width:'100', align:'center'}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '400'			//높이지정
				/* , body: {
					onclick: function(){
						selectCust(this.item.cust_no, this.item.ac_no, this.item.cust_nm);
					}
				} */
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
			
            if($("#s_cust_no").val() == "" && $("#s_ac_no").val() == "" && $("#s_cust_nm").val() == ""){
            	alert("[검색어]는 입력 해야 합니다.");
            	return ;
            }
			
			//페이지지정 (페이지 미사용시 생략가능)
			_GRID1.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRID1.page.pageSize = 20;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum);
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/mng/common/searchCustlistData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
				}
			});
		}
		
		
		//고객지정 
		function selectCust(cust_no, ac_no, cust_nm){
			
			var custNm = cust_nm;
			$("#hiddenCustNm").val(custNm);

			$.ajax({
				url: "/mng/common/searchNm.do", 
				type : "post",
				dataType : "json",
				data : $("#form1").serialize(), 
				success : function(result){	
					if(result>1){
						if($("#selectNm").val() == "0"){
							alert("동명이인의 계좌가 총 " + result + "개 입니다. 다시 한번 확인 후 선택해 주시기 바랍니다.");
							$("#selectNm").val("1");
							return;
						}else{
							parent.goSelectTargetCust(cust_no, ac_no, cust_nm);
						}
					}else{
						parent.goSelectTargetCust(cust_no, ac_no, cust_nm);
					}
				}
			}); 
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
			
			
			
			
			<form name="form1" id="form1" method="post" action="/mng/common/search_cust_page.do">
				<input type="hidden" name="pageNum" id="pageNum" value="" />
				<input type="hidden" name="cust_nm" id="hiddenCustNm" value="" />
				<input type="hidden" name="selectNm" id="selectNm" value="0" />
				<div class="searchWrap" style="min-width:450px;">
					<table class="w100">
						<tr>
							 <td>
								<table>
									<tr>
                                        <th>계좌번호</th>
                                        <td>
                                            <input type="text" name="s_ac_no" id="s_ac_no" value="${rmap.param.s_ac_no }" class="AXInput W90 search" />
                                        </td>
										<th>고객명</th>
										<td>
											<input type="text" name="s_cust_nm" id="s_cust_nm" value="${rmap.param.s_cust_nm }" class="AXInput W90 search" />
										</td>
										<!-- <th>고객번호</th> -->
										<td>
											<input type="text" name="s_cust_no" id="s_cust_no" value="${rmap.param.s_cust_no }" class="AXInput W90 search" hidden="true"/>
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