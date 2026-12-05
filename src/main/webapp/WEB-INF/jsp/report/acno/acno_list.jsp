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
			
			//$("#rpt_Ym option:eq(2)").attr("selected", "selected");
			//$("#s_rpt_trty_dscd option:eq(1)").attr("selected", "selected");
		
			//그리드생성
			_GRID1 = createGrid1();
			
			if("${rmap.param.rpt_Ym }"!=""){
				$("#rpt_Ym").val("${rmap.param.rpt_Ym }");
			}
			if("${rmap.param.cntry_cd }"!=""){
				$("#cntry_cd").val("${rmap.param.cntry_cd }");//rpt_trty_dscd
				document.form1.cntry_cd.value="${rmap.param.cntry_cd }";
			}
			if("${rmap.param.cntry_nm }"!=""){
				$("#cntry_nm").val("${rmap.param.cntry_nm }");//rpt_trty_dscd
				
			}
			if("${rmap.param.rpt_trty_dscd }"!=""){
				$("#rpt_trty_dscd").val("${rmap.param.rpt_trty_dscd }");
				document.form1.rpt_trty_dscd.value="${rmap.param.rpt_trty_dscd }";
			}
			if("${rmap.param.trty_dscd }"!=""){
				$("#rpt_trty_dscd").val("${rmap.param.trty_dscd }");
				//document.form1.trty_dscd.val("${rmap.param.trty_dscd }");
			}
			if($("#cntry_cd").val()!=""&& $("#rpt_trty_dscd").val()!=""&&$("#rpt_Ym").val()!=""&&$("#cntry_nm").val()){
				whenSubmit(1);
			}
		});
	
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의			 
			var div1 = false;//chk_rpt_Ym
			if($('#chk_rpt_Ym').is(":checked")==true){		div1=true;			}
			var div2 = false;//
			if($('#chk_rpt_trty_dscd').is(":checked")==true){		div2=true;			}
			var div3 = false;//
			if($('#chk_ddlg_brch_cd').is(":checked")==true){		div3=true;			}
			var div4 = false;//
			if($('#chk_cust_kind').is(":checked")==true){		div4=true;			}
			var div5 = false;//
			if($('#chk_cntry_cd').is(":checked")==true){		div5=true;			}
			var div6 = true;//
			//if($('#chk_cust_no').is(":checked")==true){		div6=true;			}
			
			var getColGroup = function(){
                return [
      				 {key:'status', width:'20', align:'center', formatter:'checkbox', formatterLabel:'', display:false },
                		{key:"row_no", 			label:"순번",  		width:"20", align:"center"},   
                		{key:"rpt_ym",					label:"보고년월"	, 	width:"20",	 align:"center", display:div1},
                		{key:"rpt_trty_dscd_nm",		label:"조약구분"	, 	width:"25",	 align:"center", display:div2},
                		{key:"rpt_trty_dscd",				label:"조약구분"	, 	width:"0",	 align:"center", display:false},
                		{key:"cntry_cd",				label:"국가코드"	, 	width:"15",	 align:"center", display:false},
                		{key:"cntry_nm",				label:"국가명"	, 	width:"50", align:"left", display:div5},                	
                		{key:'ddlg_brch_nm', label:'관리지점', width:'30', align:'center',display:div3  },                	
                		{key:'cust_nm', label:'고객명', width:'30', align:'center' , display:div6 },                 	
                		{key:'cust_no', label:'고객번호', width:'30', align:'center' },                	
                		{key:'cust_knd_nm', label:'구분', width:'20', align:'center',display:div4  },  
                		{key:'cust_knd', label:'구분', width:'0', align:'center' , display:false },              	
                		{key:'nw_prx_yn_nm', label:'신규/기존', width:'25', align:'center' , display:false },               	
                		{key:'acc_no', label:'계좌번호', width:'30', align:'center'   },                	
                		{key:'acc_amt', label:'보고금액', width:'30', align:'center', display:false  },                	
                		{key:'osa_adr', label:'주소', width:'130', align:'left', display:false  },                	
                		{key:'msg_no', label:'보고식별번호', width:'80', align:'center',
        		       		 formatter: function(){ 
        						return '<font color="black" onclick="docUpdate(\''+this.item.rpt_ym+'\', \''+this.item.rpt_trty_dscd+'\', \''+this.item.cntry_cd+'\', \''+this.item.cust_no+'\', \''+this.item.cust_nm+'\', \''+this.item.acc_no+'\');">'+(this.item.msg_no==undefined?'':this.item.msg_no)+'</font>';
        		       		}},                 	
                		{key:'rpt_dcm_no', label:'문서식별번호', width:'100', align:'center'  },             	
                		{key:'act_idno', label:'계좌식별번호', width:'40', align:'center'    },             	
                		{key:'rpt_yn', label:'보고여부', width:'40', align:'center'    }
                ];
            };
            var getColHead = function(){
                return {
	                heights: [30//,30
	                	],
                    rows: [
                        [
           				 	{key:'status', 		 valign:"middle" },
                            {key:"row_no", 		 valign:"middle"},
                            {key:"rpt_ym", 				 valign:"middle"},
                            {key:"rpt_trty_dscd_nm", 		 valign:"middle"},
                            {key:"rpt_trty_dscd", 		 valign:"middle"},
                            {key:"cntry_cd", 			 valign:"middle"},
                            {key:"cntry_nm", 			 valign:"middle"},
                            {key:"ddlg_brch_nm", 	     		 valign:"middle"},
                            {key:"cust_nm", 			valign:"middle"},
                            {key:"cust_no", 			valign:"middle"},
                            {key:"cust_knd_nm", 			valign:"middle"},
                            {key:"cust_knd", 			valign:"middle"},
                            {key:"nw_prx_yn_nm", 			valign:"middle"},
                            {key:"acc_no", 			valign:"middle"},
                            {key:"acc_amt", 			valign:"middle"},
                            {key:"osa_adr", 			valign:"middle"},
                            {key:"msg_no", 			valign:"middle"} ,
                            {key:"rpt_dcm_no", 			valign:"middle"} ,
                            {key:"act_idno", 			valign:"middle"},
                            {key:"rpt_yn", 			valign:"middle"}
                        ] 
                    ],
                    onclick: function(){
                        //toast.push(Object.toJSON({index:this.index, r:this.r, c:this.c, colHead:this.colHead, page:this.page}));
                    }
                };
            };

			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				//, colGroup: colGroup	//컬럼정의
				, colGroup    	: getColGroup()
				, colHead		: getColHead()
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
		
		//조회
		function whenSubmit(pageNum){			
			
			if(!$("#rpt_Ym").val()){
				alert("보고년월을 선택하세요!");
				$("#rpt_Ym").focus();
				return;
			}
			_GRID1=null;
			_GRID1 = createGrid1(); 
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/report/acno/acnoList.do",
            	async: false,
                dataType: 'JSON',
            	success: function(result){            	
            		
            		if(result.rprt_clsn_yn == undefined){
            			$("#rprtClsnYn").val("");
            		}else{            		
            			$("#rprtClsnYn").val(result.rprt_clsn_yn);
            		}
            	},
            	error:function(request, status, error){
    				//alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
    			}
            });
            $("#form1").submit();
            
          //그리드 데이타 로드
            _GRID1.setList({        		
				ajaxUrl:"/report/acno/acnoList.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});		
		}
 
		//수정화면
		function docUpdate(rpt_ym, rpt_trty_dscd, cntry_cd, cust_no, cust_nm, acc_no){
			//파라미터지정
		 
		 	$("#rpt_ym").val(rpt_ym);
		 	$("#rpt_trty_dscd").val(rpt_trty_dscd);
		 	$("#cntry_cd").val(cntry_cd);
		 	$("#custNo").val(cust_no);
		 	$("#cust_no").val(cust_no);
		 	$("#cust_nm").val(cust_nm);//alert(cust_no);
		 	$("#acc_no").val(acc_no);
		
			//파라미터추출
			var param = FormParam($("#form2")); 
 
			_MODAL1.open({				
				url:"/report/acno/docUpdate.do",
				pars:param.queryToObject(),
				method:"post",
				width:600,
				closeByEscKey:true
			});		   
			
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
        
        <form name="form2" id="form2" method="post" action="/samples/list.do">
			<input type="hidden" name="rpt_ym" id="rpt_ym" value="" />
			<input type="hidden" name="rpt_trty_dscd" id="rpt_trty_dscd" value="" />
            <input type="hidden" name="cntry_cd" id="cntry_cd" value="" />
            <input type="hidden" name="custNo" id="custNo" value="" />
            <input type="hidden" name="cust_no" id="cust_no" value="" />
            <input type="hidden" name="cust_nm" id="cust_nm" value="" />
            <input type="hidden" name="acc_no" id="acc_no" value="" />
        </form>
        
		<!-- 검색영역 -->
		
		<!-- 검색영역 -->
		<form name="form1" id="form1" method="post" action="/target/user/list.do">
			<input type="hidden" name="pageNum" id="pageNum" value="${rmap.param.pageNum }" />
            <input type="hidden" name="rptYm" id="rptYm" value="" />
			<input type="hidden" name="update_data" id="update_data" value="" />
			<input type="hidden" name="acc_no" id="acc_no" value="" />
			<input type="hidden" name="act" id="act" value="convert" />
			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td> 
						<table><%/*${rmap.param.s_ac_no }*/ %>
							<tr>
								<th class="condition">보고년월
									<input type="checkbox" name="chk_rpt_Ym" id="chk_rpt_Ym" />
								</th>
								<td>
									<fc:rptYm id="rpt_Ym" name="rpt_Ym" cssClass="AXSelect"  style="width:100px;" firstOption="<option value=''>:: 선택 ::</option>" />
								</td>
								<th>보고조약구분
									<input type="checkbox" name="chk_rpt_trty_dscd" id="chk_rpt_trty_dscd" />
								</th>
								<td>
									<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="rpt_trty_dscd" name="rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: ALL ::</option>" />
								</td>
								<th>대상국가<input type="checkbox" name="chk_cntry_cd" id="chk_cntry_cd" /></th>
								<td>
									<input type="text" name="cntry_cd" id="cntry_cd" value="" class="AXInput W50" readonly/>&nbsp;
									<input type="text" name="cntry_nm" id="cntry_nm" value="" class="AXInput W100" />&nbsp;
									<a href="#" onclick="searchComCntry();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
									<button class="AXButtonSmall Gray" type="button" onclick="deleteComCntry();">삭제</button>
								</td>
							</tr>
							<tr>
								<th>관리지점
									<input type="checkbox" name="chk_ddlg_brch_cd" id="chk_ddlg_brch_cd" /></th>
								<td>
									<fc:brch id="ddlg_brch_cd" name="ddlg_brch_cd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
								</td>	
								<th align="right">고객구분
									<input type="checkbox" name="chk_cust_kind" id="chk_cust_kind" /></th>
								<td>
									<fc:code upperCd="701" id="cust_kind" name="cust_kind" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
								</td>
								<th>고객조회<!-- input type="checkbox" name="chk_cust_no" id="chk_cust_no" / -->
									</th>
								<td>
									<input type="text" name="cust_no" id="cust_no" value="" class="AXInput W50" title="고객번호" />&nbsp;
                                    <input type="text" name="cust_nm" id="s_cust_nm" value="" class="AXInput W100" title="고객명" />&nbsp;
									<a href="#" onclick="searchTargetCust();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
									<button class="AXButtonSmall Gray" type="button" onclick="deleteTargetCust();">삭제</button>
								</td>	
							</tr>  
							<tr> 
								<th>보고구분</th>
								<td>
									<fc:code upperCd="GD_M_RPT_RSL.TRTY_DSCD" id="trty_dscd" name="trty_dscd" cssClass="AXSelect" style="width:100px;" />
								</td> 	
								<th>계좌번호조회</th>
                                <td>
                                    <input type="text" name="acc_no" id="acc_no" value="${rmap.param.ac_no }" class="AXInput W100" title="계좌번호" />
                                </td>	
								<th>보고번호조회</th>
                                <td>
                                    <input type="text" name="msg_no" id="msg_no" value="${rmap.param.msg_no }" class="AXInput W100" title="계좌번호" />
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
		<!-- //검색영역 --> 
		<!-- 버튼영역 -->
		 <div>
			<div style="float:right; margin:10px;">
			<!-- 	<button class="AXButton Green" type="button" id="btn_rprt_clsn_y" onclick="">문서번호 확정</button>  --> 
				
				
				<!-- button class="AXButton Sky" type="button"  id="btn_rprt_create" onclick="">보고서 생성</button -->
			</div>
		</div>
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