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
/**
 * Require Files for AXISJ UI Component...
 * Based        : jQuery
 * Javascript   : AXJ.js, AXGrid.js, AXInput.js, AXSelect.js
 * CSS          : AXJ.css, AXGrid.css, AXButton.css, AXInput.css, AXSelecto.css
 */
	AXConfig.AXGrid.fitToWidthRightMargin = -1;
	
	var pageID = "AXGrid";    
	var AXGrid_instances = [];
	var fnObj = {
	    pageStart: function(){
	        fnObj.grid.bind();
	
	    },
	    grid: {
	        target: new AXGrid(),
	        bind: function(){
	            window.myGrid = fnObj.grid.target;
	
	            var getColGroup = function(){
	                return [							
	                        {key:"status", label:"no", width:"30", align:"center", formatter:"checkbox", formatterLabel:""
								,checked:function(val){
									if(this.value == "Y")return true;
								}	
							},            			
							{key:"empNo", label:"사원번호", width:"100"},
							{key:"empNm", label:"사원명", width:"100"},
							{key:"brchCd", label:"지점코드", width:"100", align:"center"},
							{key:"brchNm", label:"지점명", width:"100"}
							
	                ];
	            };
	            myGrid.setConfig({
	                targetID    	: "AXGridTarget",
	                sort        	: true, //정렬을 원하지 않을 경우 (tip
	                colHeadTool 	: true, // column tool use
	                fitToWidth  	: true, // 너비에 자동 맞춤
	                colGroup    	: getColGroup(),
	                remoteSort		: false, // 서버에서 정렬을 처리(서버에서 별도 처리 필요)합니다. 헤더 클릭시 'sortBy=cost desc' 형식의 정렬 정보가 ajax 요청에 포함됩니다.
	                colHeadAlign	: "center", // 헤드의 기본 정렬 값. colHeadAlign 을 지정하면 colGroup 에서 정의한 정렬이 무시되고 colHeadAlign : false 이거나 없으면 colGroup 에서 정의한 속성이 적용됩니다.
	                height			: "350",
	                body        : {
	                    onclick: function(){
	                        //toast.push(Object.toJSON({ "event": "click", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
	                    },
	                    /* ondblclick 선언하면 onclick 이벤트가 0.25 초 지연 발생 됩니다. 주의 하시기 바람니다. */
	                    ondblclick: function(){
	                        //toast.push(Object.toJSON({ "event": "dblclick", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
	                    	//onDblClickRow(this.item.listgr_cd , this.item.list_cd);
	                    },
	                    addClass: function(){
	                    	// red, green, blue, yellow, white, gray
	                        if(this.index % 2 == 0){
	                            return "blue";
	                        }else{
	                            return "white";
	                        }
	                    },
	                    onchangeScroll: function(){
	                        //trace(this);
	                        for(var i=this.startIndex;i<this.endIndex+1;i++){
	                            $("#AXdate_"+i).bindDate({align:"right", valign:"top",
	                                onchange:function(){
	                                    trace(this.objID);
	                                    var myi = this.objID.substr(this.objID.lastIndexOf("_").number()+1);
	                                    myGrid.list[myi].regDate = this.value;
	                                }
	                            });
	                        }
	                    }
	                },
	                page: {
	                    display: false,
	                    paging: false,
	                    status:{formatter: null}
	                },
	                emptyListMSG: "<spring:message code='info.nodata.msg' />"
	            });	            
	        },
	        
	        deleteItem: function(index) {
	            $.Event(event).stopPropagation(); // 버튼클릭 이벤트가 row click 이벤트를 발생시키지 않도록 합니다.
	            var item = myGrid.list[index];
	            toast.push('deleteItem: ' + $.param(item).dec());
	        },
	        getExcel: function(type){
	            var obj = myGrid.getExcelFormat(type);
	            trace(obj);
	            $("#printout").html(Object.toJSON(obj));
	        },
	        getSelectedItem: function(){
	            trace( this.target.getSelectedItem() );
	            toast.push('콘솔창에 데이터를 출력하였습니다.');
	        }
	    },
	    emptyList: function(){
	    	myGrid.setList({
				ajaxUrl:'/system/listUsrAuth/insert_page_data.do', 
				ajaxPars: {
					"brchCd" 	: 	$("#brchCd").val(),					
					"empNo" 	: 	$("#emp_No").val(),
					"empNm" 	: 	$("#emp_Nm").val()						
				}, 
				onLoad:function(){
				}
			});	    	
	    },	       
	    myGridSave: function(colSeq){
	    	//alert(myGrid.list);
	    	//AXUtil.alert(myGrid.list);        
	    	
			var checkedList = myGrid.getCheckedList(colSeq);// colSeq
            
            if(checkedList.length <= 0){
            	alert("대상을 선택하세요");
            	return;
            }
	    	
	    	$("body").click();
	    	
	    	$.ajax({
				url: "/system/listUsrAuth/insert.do",
				type : "post",
				dataType : "json",
				data : "authrCd="+$("#authr_Cd").val()+"&update_data="+Object.toJSON(myGrid.list).enc(),
				timeout : 10000,
				success : function(result){				
	
					if(result.resultCode == "true"){
						//alert('a');
						alert(result.resultMsg);
						fnObj.emptyList();
						parent.fnObj.emptyList();
					}else{
						alert(result.resultMsg);
						//alert('b');
					} 
					
				},
				error:function(request, status, error){
					alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
				} 
			});
	    },
		reloadList: function(){
		    myGrid.reloadList();
		}
	};
	jQuery(document.body).ready(function() {       
	    fnObj.pageStart();
	    
	    //권한조회
	    getAuthList();
	    
	    //inputBox 엔터키 이벤트
	    jQuery('#emp_No').keydown(function(e){        	
	    	if(e.keyCode=='13'){
	    		fnObj.emptyList();
	        	return false;
	    	}
	    });
		
	    jQuery('#emp_Nm').keydown(function(e){        	
	    	if(e.keyCode=='13'){
	    		fnObj.emptyList();
	        	return false;
	    	}
	    });
	});

//]]>
</script>
</head>

<body>

	<!-- /popup -->
	<div class="popup">
		<div class="head">사용자 권한 등록
		</div>
		<div class="popCont">
		
		
			<form name="listForm" id="listForm" method="post" action="/system/listUsrAuth/insert_page.do">			
			<input type="hidden" name="brchCd" id="brchCd" value="${param.brch_Cd}"/>			
			
			<div class="searchWrap" style="min-width:400px;">
				<table>
					<tr>
					 <td>
						<table>
							<tr>
							<th class="condition">사원번호</th>
							<td>
								<input type="text" name="emp_No" id="emp_No" value="" class="AXInput W100" />
							</td>
							<th class="condition">사원명</th>
							<td>
								<input type="text" name="emp_Nm" id="emp_Nm" value="" class="AXInput W100" />
							</td>							
							</tr>
						</table>
					 <td>
					 	<button class="AXButton Blue" type="button" id="btn_search" onclick="fnObj.emptyList();"><spring:message code='button.search' /></button>					 	
					 	<button class="AXButton Blue" type="button" id="btn_save" onclick="fnObj.myGridSave(0);"><spring:message code='button.save' /></button>					 	
					 </td>
					 <th class="condition">권한명</th>
					 <td>								
						<select name="authr_Cd" id="authr_Cd" class="AXSelect"/>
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
			<div id="printout"></div>

		</div>
	</div>
	<!-- //popup -->

</body>
</html>