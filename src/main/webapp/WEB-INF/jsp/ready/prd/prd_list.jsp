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
		var _MODAL1 = new AXModal();
		
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");	
			
			//그리드생성
			_GRID1 = createGrid1();
			
			//엔터키 처리
			$("#s_gd_nam").on('keydown', function(e) {
				if (e.keyCode == 13) {
					whenSubmit();
				}
			});
			
		});
	
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:'status', width:'30', align:'center', formatter:"checkbox", formatterLabel:""}
				
				,{key:"rpt_ym_nm", label:"보고년월", width:"80", align:"center"} 
				,{key:'rpt_trty_dscd_nm', label:'보고조약구분', width:'90', align:'center'}
				,{key:'lgrtp_nm', label:'대분류명', width:'100', align:'left'}
				
				,{key:"rpt_ym", label:"보고년월코드", width:"100", align:"center", display:false} 
				,{key:'rpt_trty_dscd', label:'보고조약구분코드', width:'100', align:'center', display:false}
				,{key:"lgrtp_cd", label:"대분류코드", width:"100", align:"center", display:false} 
				,{key:"midtp_cd", label:"중분류코드", width:"100", align:"center", display:false} 
				,{key:"smtp_cd", label:"소분류코드", width:"100", align:"center", display:false} 
				,{key:"detl_tp_cd", label:"상세분류코드", width:"100", align:"center", display:false} 
				,{key:"prd_dscd", label:"상품구분코드", width:"100", align:"center", display:false} 
				,{key:"gd_cd", label:"종합자산상품코드/분류코드", width:"100", align:"center", display:false}
				,{key:"midtp_nm", label:"중분류명", width:"100", align:"left", display:false} 
				,{key:'smtp_nm', label:'소분류명', width:'100', align:'left', display:false}
				,{key:'detl_tp_nm', label:'상세분류명', width:'200', align:'left', display:false}
				,{key:'gd_nam', label:'상품명', width:'200', align:'left', display:false}
				,{key:'act_dscd_nm', label:'계좌구분', width:'80', align:'center', display:false}
				,{key:'rpt_yn', label:'보고서적용여부', width:'100', align:'center',
					formatter:function(){
						
						var obj = "<select id='rpt_yn_"+ (this.index) +"' class=\"AXSelect W80\" onchange='afterSelectUpdate("+ this.index +");return false;'>";
						obj += "<option value=\"Y\" "+ ((this.item.rpt_yn == "Y") ? "selected='selected'" : "") +">Y</option>";
						obj += "<option value=\"N\" "+ ((this.item.rpt_yn == "N") ? "selected='selected'" : "") +">N</option>";
						obj += "</select>";
						return obj;
					}
			}
				
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '600'			//높이지정
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}
		

		//셀렉트 박스 변경시 
		function afterSelectUpdate(idx){
			
			_GRID1.checkedColSeq(0, true, idx);	//체크박스 선택
			_GRID1.updateItem(0, 17, idx, $("#rpt_yn_" + idx).val());//그리드 Item값 변경
		}

	
		//조회
		function whenSubmit(){
			
			if($.trim($("#s_rpt_ym").val()) == ""){
				alert("보고년월을 선택하세요");
				$("#s_rpt_ym").focus();
				return;
				
			}else if($.trim($("#s_rpt_trty_dscd").val()) == ""){
				alert("보고조약구분을 선택하세요");
				$("#s_rpt_trty_dscd").focus();
				return;
				
			}else if($.trim($("#s_prd_dscd").val()) == ""){
				alert("상품구분을 선택하세요");
				$("#s_prd_dscd").focus();
				return;
			}
			
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/ready/prd/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});
			
		}

		
		//수정처리
		function whenUpdate(){

			var row_cnt = _GRID1.getCheckedList(0).length;
			if(row_cnt < 1){
				alert("저장 대상이 없습니다!");
				return;
			}
			
			if(confirm("저장 하시겠습니까?")){

				//한글전달 위해 인코딩(필수)
				var update_data = Object.toJSON(_GRID1.getCheckedList(0)).enc();
				$("#update_data").val(update_data);
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/prd/updateExecute.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					whenSubmit();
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
	<!-- GNB 영역 -->			
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>				
	
	<!-- LNB 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>		

	<!-- Content 영역 -->
	<div class="content">
		<!-- 타이틀 영역 -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- ############################################################ -->
		<!-- Coding Area Start -->




		<!-- 검색영역 -->
		<form name="form1" id="form1" method="post" action="/ready/prd/list.do">
			<input type="hidden" name="update_data" id="update_data" value="" />
			<input type="text" name="temp" id="temp" value="" style="visibility: hidden;" />
			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
								<th class="condition">보고년월</th>
								<td>
									<fc:rptYm id="s_rpt_ym" name="s_rpt_ym" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: 선택 ::</option>" />
								</td>
								<th class="condition">보고조약구분</th>
								<td>
									<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: 선택 ::</option>" />
								</td>
								<th class="condition">상품구분</th>
								<td>
									<fc:code upperCd="GD_M_MAT_PRD.PRD_DSCD" id="s_prd_dscd" name="s_prd_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: 선택 ::</option>" />
								</td>
							</tr>
							<tr>
								<th >상품명</th>
								<td colspan="5">
									<input type="text" name="s_gd_nam" id="s_gd_nam" value="" class="AXInput W300" />
								</td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" onclick="whenSubmit();return false;">
					 		<!-- 검색 -->
					 		<spring:message code='button.search' />
				 		</button>
				 		<button class="AXButton Blue" type="button" onclick="whenUpdate();return false;">
				 			<!-- 저장 -->
				 			<spring:message code='button.save' />
				 		</button>
					 </td>
					 </tr>
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->

		<!-- 단락 간격 -->
		<div class="mt40"></div>
		
		
		<!-- 그리드 영역 -->
		<div id="_GRID1" class="gridWrap" style="clear:both;"></div>
		
		
		
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->

	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
</body>
</html>