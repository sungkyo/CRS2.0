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
		var _GRID2 = null;		
	
		//JQuery Ready
		$(document).ready(function() {
			$("#custKnd").val(1);			
			
			//지점CS팀장, 
			if("${rmap.param.in_all_authrcd }" == "STF_CM" || "${rmap.param.in_all_authrcd }" == "STF_BR" || "${rmap.param.in_all_authrcd }" == "MNG_BR"){
				$("#s_ddlg_brch_cd").attr("disabled", true);
				$("#s_ddlg_brch_cd").val("${rmap.param.in_all_brchcd}");
			}else{
				$("#s_ddlg_brch_cd").val("${rmap.param.s_ddlg_brch_cd}");
				$("#s_ddlg_brch_cd").attr("disabled", false);	
			}
			
			//그리드생성
			_GRID1 = createGrid1();
			_GRID2 = createGrid2();
			
			$('#tab1').on('click', function () {
				
				$("#custKnd").val(1);
				
				$('#_GRID1').show();
				$('#_GRID2').hide();
				
				$('#tab1').addClass('selected');
				$('#tab2').removeClass('selected');
				
				_GRID1.windowResize();
				_GRID2.windowResize();
			});
			
			$('#tab2').on('click', function () {
				
				$("#custKnd").val(2);
				
				$('#_GRID1').hide();
				$('#_GRID2').show();
				
				$('#tab1').removeClass('selected');
				$('#tab2').addClass('selected');				
				
				_GRID1.windowResize();
				_GRID2.windowResize();
			});
			
		});
	
		
		//개인 그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:"rn", label:"순번", width:"50", align:"center"}
				,{key:'ddlg_brch_nm', label:'할당지점명', width:'100', align:'left'}
				,{key:'ddlg_mg_emp_nm', label:'담당자명', width:'80', align:'left'} 
				,{key:'cust_no', label:'고객번호', width:'100', align:'center', display:false}
				,{key:'cust_nm', label:'고객명', width:'100', align:'center'}
				,{key:'acc_no', label:'계좌번호', width:'100', align:'center'}
				,{key:'rpt_trty_dscd_nm', label:'보고조약구분', width:'80', align:'center'}
				,{key:'cntry_nm', label:'국가명', width:'80', align:'center'}
				,{key:'mbl_no', label:'핸드폰번호', width:'100', align:'center'}
				,{key:'home_post', label:'우편번호', width:'100', align:'center'}
				,{key:'home_addr', label:'주소', width:'100', align:'center'}
				,{key:'email', label:'이메일주소', width:'100', align:'center'}
				,{key:"rpt_xcn_yn", label:"제외여부",  width:"80", align:"center", formatterLabel:"제외여부", sort:false 
					, formatter:"checkbox"
					, checked:function(){
							if(this.value == "Y")return true;
							if(this.value == "Y"){
							//	_GRID1.onDataCellClicked(13);
							} 
					}
				}
				,{key:'rmk', label:'비고', width:'150', align:'center'  ,
					editor:{type:"text"} 
					,formatter:function(){
						return '<input type="text" name="rmk1" id="rmk1" value="'+(this.item.rmk)+'" onclick="if(checkArg(this.value)){this.value=null;}" onfocusout="gridEdit('+(this.index)+',this.value);" />';
					}
				}
				,{key:'rpt_ym', label:'년월', width:'100', align:'center', display:false}
				,{key:'lt_dt', label:'처리일자', width:'100', align:'center',
					formatter: function(){ 
						return '<font color="black">'+(this.item.rpt_xcn_yn=="Y"?this.item.lt_dt:"")+'</font>';
	       			}
				}
				,{key:'lt_id_nm', label:'처리자', width:'100', align:'center',
					formatter: function(){ 
						return '<font color="black">'+(this.item.rpt_xcn_yn=="Y"&&this.item.rpt_xcn_yn!=undefined?this.item.lt_id_nm:"")+'</font>';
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
				, page: {				//페이지 정의(페이지 미사용시 삭제)
					display: false,
					paging: false,
					status:{formatter: null},
					onchange: function (pageNum){
						//그리드 페이징 처리
						//console.log("page.onchange", pageNum);
						whenSubmit(pageNum);
					}
				}
				, body: {
					//이벤트 핸들러 정의
					onclick: function(e) { 
						//alert(e);
						if(e==12){
						//	onDblClickRow(this.item.listgr_cd , this.item.list_cd);
						}
						//console.log("onclick!", e);
					},
					ondblclick: function(e){
						//alert(e);
						//console.log("ondblclick!", e);
                    }
				}
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			grid.click(12);
			return grid;
		}
		function checkArg(arg){
			if(arg=="제외시 필수 입력항목"){
				return true;
			}else{
				return false;
			}
		}
		function gridEdit(idx, arg){ 
			try{
				if(arg!="제외시 필수 입력항목"){
					var rmk = $('input[name=rmk]').val();
					Object.toJSON(_GRID1.list).enc();
					var list =  _GRID1.getCheckedListWithIndex(12);
				//	list[idx].item.rmk=arg;
					if(arg==""||"제외시 필수 입력항목"==arg){
						alert("비고내용이 필요합니다.");
						return false;
					} 
				}
			}catch(err){
			//	alert("gridEdit="+err);
			} 
		}  
		function gridEdit1(){ 
			var retV=false;
			var i = 0;
			var idx = 0;
			try{ 
				var list = null;
				if ($("#custKnd").val() == '1') {
					list =  _GRID1.getCheckedListWithIndex(12);
				}else if($("#custKnd").val() == '2') {
					list =  _GRID2.getCheckedListWithIndex(12);
				}
				
				for(var i = 0; i < list.length; i++){
					 idx = list[i].index; 
					 item = list[i].item;
						_GRID1.list[idx].rmk = document.all.rmk1[idx].value;
						
						if("제외시 필수 입력항목"==document.all.rmk1[idx].value||""==document.all.rmk1[idx].value){
						//	alert(idx+"\n"+list[i].item.rmk+"\n"+("제외시 필수 입력항목"==document.all.rmk1[idx].value)+"\n"+(""==document.all.rmk1[idx].value));
							alert("보고제외" + (i+1)+"번째 로우 비고 컬럼에 제외사유를 입력 바랍니다."); 
							
							return false;
							break;
							//retV = false;
						}else{
							retV = true;
						} 
				//	}
					
				} 
					 
			}catch(err){
				alert("gridEdit1="+ err+"\n i="+i+"   idx="+idx);
			} 
			return true;
		}  
		//법인 그리드 생성
		function createGrid2() {
			
			//컬럼정의
			var colGroup = [
				 {key:"rn", label:"순번", width:"50", align:"center"}
				,{key:'ddlg_brch_nm', label:'할당지점명', width:'100', align:'left'}
			    ,{key:'ddlg_mg_emp_nm', label:'담당자명', width:'80', align:'left'}  
				,{key:'cust_no', label:'고객번호', width:'100', align:'center', display:false}
				,{key:'cust_nm', label:'고객명', width:'100', align:'center'}
				,{key:'acc_no', label:'계좌번호', width:'100', align:'center'}
				,{key:'cust_eng_nm', label:'법인영문명', width:'100', align:'center'}
				,{key:'rpt_trty_dscd_nm', label:'보고조약구분', width:'100', align:'center'}
				,{key:'cntry_nm', label:'국가명', width:'100', align:'center'}
				,{key:'cntry_nm', label:'국가명', width:'100', align:'center'}
				,{key:'fin_yn', label:'금융기관여부', width:'100', align:'center'}
				,{key:'gov_yn', label:'국가기관여부', width:'100', align:'center'}
				,{key:'lst_yn', label:'상장여부', width:'100', align:'center'}
				,{key:"rpt_xcn_yn", label:"제외여부",  width:"80", align:"center", formatter:"checkbox", formatterLabel:"제외여부", sort:false, 
					checked:function(val){
							if(this.value == "Y")return true;
						}  
				}
				,{key:'rmk', label:'비고', width:'150', align:'center'  ,
					editor:{type:"text"} 
					,formatter:function(){
						return '<input type="text" name="rmk1" id="rmk1" value="'+(this.item.rmk)+'" onclick="if(checkArg(this.value)){this.value=null;}" onfocusout="gridEdit('+(this.index)+',this.value);" />';
					}
				}
				,{key:'rpt_ym', label:'년월', width:'100', align:'center', display:false}
				,{key:'lt_dt', label:'처리일자', width:'100', align:'center',
					formatter: function(){ 
						return '<font color="black">'+(this.item.rpt_xcn_yn=="Y"?this.item.lt_dt:"")+'</font>';
	       			}
				}
				,{key:'lt_id_nm', label:'처리자', width:'100', align:'center',
					formatter: function(){ 
						return '<font color="black">'+(this.item.rpt_xcn_yn=="Y"?this.item.lt_id_nm:"")+'</font>';
	       			}
				}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID2'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '600'			//높이지정
				, page: {				//페이지 정의(페이지 미사용시 삭제)
					display: false,
					paging: false,
					status:{formatter: null},
					onchange: function (pageNum){
						//그리드 페이징 처리
						//console.log("page.onchange", pageNum);
						whenSubmit(pageNum);
					}
				}
				, body: {
					//이벤트 핸들러 정의
					onclick: function(e) {
						//console.log("onclick!", e);
					},
					ondblclick: function(e){
						//console.log("ondblclick!", e);
                    }
				}
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}

	function thisVal(){
		return '';
	}
		//조회
		function whenSubmit(pageNum){
			
			/* alert(FormParam($("#form1")));
			
			//페이지지정 (페이지 미사용시 생략가능)
			_GRID1.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRID1.page.pageSize = 20;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum); */
			
			if(!$("#rpt_Ym").val()){
				alert("보고년월을 선택하세요!");
				$("#rpt_Ym").focus();
				return;
			}	
			
			/* if(!$("#s_rpt_trty_dscd").val()){
				alert("보고조약구분을 선택하세요!");
				$("#s_rpt_trty_dscd").focus();
				return;
			} */
			
			//그리드 데이타 로드			
			//개인
			if ($("#custKnd").val() == '1') {
				_GRID1.setList({        		
					ajaxUrl:"/report/exp/corp/psnrList.do", 
					ajaxPars: FormParam($("#form1")), 
					onLoad:function(){
						//console.log("Data Load");
					}
				});
			}
			
			//법인
			if ($("#custKnd").val() == '2') {
				_GRID2.setList({        		
					ajaxUrl:"/report/exp/corp/corpList.do", 
					ajaxPars: FormParam($("#form1")), 
					onLoad:function(){
						//console.log("Data Load");
					}
				});
			}
			
		}
		
		//grid저장
		function myGridSave(){
			
		if(gridEdit1()){
			//개인
			if ($("#custKnd").val() == '1') {
				$.ajax({
	        		url: "/report/exp/corp/psnrUpdate.do",
	    			type : "post",
	    			dataType : "json",
	    			data : "update_data="+Object.toJSON(_GRID1.list).enc(),
	    			timeout : 10000,
	    			success : function(result){				
	
	    				if(result.resultCode == "true"){
	    					alert(result.resultMsg);
	    				}else{
	    					alert(result.resultMsg);
	    				} 
	    				
	    			},
	    			error:function(request, status, error){
	    				//alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
	    			} 
	    		});
			}
			
			//법인
			if ($("#custKnd").val() == '2') {
				$.ajax({
	        		url: "/report/exp/corp/corpUpdate.do",
	    			type : "post",
	    			dataType : "json",
	    			data : "update_data="+Object.toJSON(_GRID2.list).enc(),
	    			timeout : 10000,
	    			success : function(result){				
	
	    				if(result.resultCode == "true"){
	    					alert(result.resultMsg);
	    				}else{
	    					alert(result.resultMsg);
	    				} 
	    				
	    			},
	    			error:function(request, status, error){
	    				//alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
	    			} 
	    		});
			}
		}
	}
		
		
		 /**
	     * 엑셀파일 다운로드
	     */
	    function fncExcelDownLoad(){
	        
	       // $("#rptYm").val($("#rpt_Ym").val());
	        
            //개인
            if ($("#custKnd").val() == '1') {
                $("#form1").attr({
                    action  : "/report/exp/psnrList_edata.do",
                    target  : "_self",
                    method  : "post"
                }).submit();
            }
            
            //법인
            if ($("#custKnd").val() == '2') {
                $("#form1").attr({
                    action  : "/report/exp/corpList_edata.do",
                    target  : "_self",
                    method  : "post"
                }).submit();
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
		<form name="form1" id="form1" method="post" action="/samples/list.do">
			<input type="hidden" name="pageNum" id="pageNum" value="" />
			<input type="hidden" name="id" id="id" value="" />
			<input type="hidden" name="custKnd" id="custKnd" value="" />			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
						<td>
							<table>
								<colgroup>
									<col width="80px" /><col/>
									<col width="100px" /><col/>
									<col width="70px" /><col/>
								</colgroup>
								<tr>
									<th class="condition">보고년월</th>
									<td>
										<fc:rptYm id="rpt_Ym" name="rpt_Ym" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: 선택 ::</option>" />
									</td>
									<th class="condition">보고조약구분</th>
									<td>
										<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th>국가</th>
									<td>
										<input type="text" name="s_cntry_cd" id="s_cntry_cd" value="" class="AXInput W30" readonly/>&nbsp;
										<input type="text" name="s_cntry_nm" id="s_cntry_nm" value="" class="AXInput W70" />&nbsp;
										<a href="#" onclick="searchComCntry();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
										<button class="AXButtonSmall Gray" type="button" onclick="deleteComCntry();">삭제</button>
									</td>
								</tr>
							</table>
					 	</td>
					 	<td class="middleRight"></td>
					</tr>
					<tr>
						<td>
							<table>
								<colgroup>
									<col width="80px" /><col/>
									<col width="100px" /><col/>
									<col width="70px" /><col/>
								</colgroup>
								<tr>
									<th>할당지점</th>
								    <td>
									    <fc:brch id="s_ddlg_brch_cd" name="s_ddlg_brch_cd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
								    </td>
									<th>제외여부</th>
									<td>
										<select name="s_rpt_xcn_yn" id="s_rpt_xcn_yn" Class="AXSelect" style="width:100px;">			
										<option value="">전체</option>
										<option value="Y">Y</option>
										<option value="N">N</option>
										</select>
									</td>
									<th>고객명</th>
									<td>
										<input type="text" name="s_cust_nm" id="s_cust_nm" value="" class="AXInput W120 search" />
									</td>
								</tr>
							</table>
					 	</td>
					 	<td class="middleRight">
					 		<button class="AXButton Blue" type="button" onclick="whenSubmit(1);return false;">
						 		<!-- 검색 -->
						 		<spring:message code='button.search' />
					 		</button>
					 		<button class="AXButton Blue" type="button" onclick="myGridSave();return false;">
					 			<!-- 저장 -->
					 			<spring:message code='button.save' />
					 		</button>
					 	</td>
					</tr>
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->
		<div>
            <div style="float:right; margin:10px;">
                <button class="AXButton Green" type="button" id="btnExcel" onclick="fncExcelDownLoad()">엑셀다운로드</button>
            </div>
        </div>
		<!-- 단락 간격 -->
		<div class="mt40"></div>
		
		<div class="subTab" style="position:relative;">
			<ul class="tabMenu">
				<li id="tab1" style="min-width:80px; text-align:center;" class="selected"><a href="#" onclick="return false;">개인</a></li>
				<li id="tab2" style="min-width:80px; text-align:center;"><a href="#" onclick="return false;">기업</a></li>				
			</ul>			
		</div>
		<!-- 그리드 영역 -->
		<div id="_GRID1" class="gridWrap" style="clear:both;"></div>
		<div id="_GRID2" class="gridWrap" style="clear:both;display:none"></div>
		
		
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->

	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
</body>
</html>