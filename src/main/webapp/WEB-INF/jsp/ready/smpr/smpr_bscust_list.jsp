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
			
			//그리드생성
			_GRID1 = createGrid1();
			
			//초기데이타 로드
			//whenSubmit();
			
		});
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:"snp", label:"일련번호", width:"100", align:"center", display:false} 
				,{key:"sno", label:"순번", width:"40", align:"center", display:true} 
				,{key:"cust_knd_nm", label:"개인법인구분", width:"100", align:"center"} 
				,{key:"mg_brch_nm", label:"관리지점", width:"80", align:"center"} 
				,{key:"cust_no", label:"고객번호", width:"100", align:"center"} 
				,{key:'cust_nm', label:'고객명', width:'120',align:'center',
		       		formatter: function(){
		       			//이벤트연결
						return '<font color="blue" onclick="selectCust(\''+this.item.snp+'\', \''+this.item.cust_no+'\', \''+this.item.cust_nm+'\');">'+this.item.cust_nm+'</font>';
		       		}
				}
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
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}

	
		//조회
		function whenSubmit(){
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/ready/smpr/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});
		}
		
		//고객지정 
		function selectCust(snp, cust_no, cust_nm){
			opener.selectCust(snp, cust_no, cust_nm);
			window.close();
		}
	
		
		
		
	</script>
</head>
<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">대표고객 지정</div>
		<div class="popCont">
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
			
			
			
			
			<form name="form1" id="form1" method="post" action="/ready/smpr/bscust/list.do">
				<input type="hidden" name="s_tab_cust_knd" id="s_tab_cust_knd" value="${rmap.param.s_tab_cust_knd }" />
				<div class="searchWrap" style="min-width:400px;">
					<table class="w100">
						<tr>
							 <td>
								<table>
									<tr>
										<th>고객번호</th>
										<td>
											<input type="text" name="s_cust_no" id="s_cust_no" value="" class="AXInput W90 search" />
										</td>									
										<th>고객명</th>
										<td>
											<input type="text" name="s_cust_nm" id="s_cust_nm" value="" class="AXInput W150 search" />
										</td>
									</tr>
								</table>
							 </td>
							 <td class="middleRight">
							 	<button class="AXButton Blue" type="button" onclick="whenSubmit();return false;">검색</button>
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