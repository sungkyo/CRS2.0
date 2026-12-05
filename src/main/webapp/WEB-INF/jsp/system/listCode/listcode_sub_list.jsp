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
                            {key:"num", label:"번호", width:"30", align:"center"},    						
    						{key:"upperCd", label:"상위코드", width:"50"},
    						{key:"upperNm", label:"상위코드명", width:"100"},
    						{key:"code", label:"코드", width:"50",
    				       		formatter: function(){
    								//링크팝업일때 파란색              							
    								return '<font color="blue" onclick="goUpdatePage(\''+this.item.code+'\');">'+this.item.code+'</font>';
    				       		}
    						},
    						{key:"cdName", label:"코드명", width:"200" ,formatter:"string",
    							formatter:function(){
    								//링크팝업일때 파란색              							
    								return '<font color="blue" onclick="goUpdatePage(\''+this.item.code+'\');">'+this.item.cdName+'</font>';
    							}
    						},
    						{key:"isuse", label:"사용여부",  width:"40", align:"center"},	 	    					
    						{
    							key:"del", label:"삭제", width:"40", align:"center",
    							formatter: function(){
    								return '<input type="button" name="delete" value="삭제" class="AXButtonSmall"/>';
    							}	
    							,
    							editor: {
    										type: "finder",
    										formatter: function(){
    																return (this.item.code || "");
    															},
    										finder: {
    													onclick: function(){
    																		//alert(this.item.list_cd);
    																		$("#code").val(this.item.code);
    																		goDelete();
    																}
    															}
    														}
    													}
    						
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
                    height			: "360",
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
                /**
				페이지 로딩시 데이터 가져오기
				*/
				myGrid.setList({
					ajaxUrl : "/system/listCode/sub_list_data.do",
					ajaxPars: {
						"upperCd" 	: 	$("#upperCd").val(),					
						"cdLvl" 	: 	$("#cdLvl").val(),
						"cdName" 	: 	$("#searchtext").val()						
					},
					onLoad  : function(){
						//trace(this);						
					}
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
				ajaxUrl:"/system/listCode/sub_list_data.do", 
				ajaxPars: {
					"upperCd" 	: 	$("#upperCd").val(),					
					"cdLvl" 	: 	$("#cdLvl").val(),
					"cdName" 	: 	$("#searchtext").val()						
				}, 
				onLoad:function(){
				}
			});
        },             
		reloadList: function(){
		    myGrid.reloadList();
		}
    };
    jQuery(document.body).ready(function() {       
        fnObj.pageStart();
        
        //inputBox 엔터키 이벤트
        jQuery('#searchtext').keydown(function(e){        	
        	if(e.keyCode=='13'){
	        	fnObj.emptyList();
	        	return false;
        	}
        });
    });
    
    function goInsertPage(){
		$("#listForm").attr({
			action 	: "/system/listCode/sub_insert_page.do",
			target	: "_self",
			method	: "post"
		}).submit();
	}
    
    function goUpdatePage(code){
    	$("#code").val(code);
    	
		$("#listForm").attr({
			action 	: "/system/listCode/sub_update_page.do",
			target	: "_self",
			method	: "post"
		}).submit();
	}
    
	function goDelete(){
		if(!confirm("<spring:message code='common.delete.msg' />")){
			return false;
		}		
		
		$.ajax({
			url: "<c:url value='/system/listCode/sub_delete.do'/>",
			type : "post",
			dataType : "json",
			data : $("#listForm").serialize(),
			timeout : 10000,
			success : function(result){
				
				if(result.resultCode == "true"){
					alert(result.resultMsg);
					fnObj.emptyList();
				}else{
					alert(result.resultMsg);
				}
				
			},
			error:function(request, status, error){
				alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
			}
		});
	}
	
//]]>
</script>

</head>

<body>

	<!-- /popup -->
	<div class="popup">
		<div class="head">하위코드 관리
		</div>
		<div class="popCont">
			
			<form name="listForm" id="listForm" method="post" action="/system/listCode/sub_list.do">
			<input type="hidden" name="upperCd" id="upperCd" value="${param.upperCd}"/>						
			<input type="hidden" name="cdLvl" id="cdLvl" value="${param.cdLvl}"/>
			
			<input type="hidden" name="code" id="code" value="${param.code}"/>			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
							<th class="condition">코드명</th>
							<td>
								<input type="text" name="searchtext" id="searchtext" value="" class="AXInput W200" />
							</td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" id="btn_search" onclick="fnObj.emptyList();"><spring:message code='button.search' /></button>
					 	<button class="AXButton Blue" type="button" id="btn_create"  onclick="goInsertPage();"><spring:message code='button.create' /></button>
<%-- 					 	<button class="AXButton Sky" type="button" id="btn_save" onclick="fnObj.myGridSave();"><spring:message code='button.save' /></button>					 	 --%>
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