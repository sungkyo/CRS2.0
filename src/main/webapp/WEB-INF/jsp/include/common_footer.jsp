<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<script type="text/JavaScript">
$(function(){
	$(".btn_fold").bind("click",function(){
		$(".lnbcont").toggle();
		if($(".lnbcont").css("display")=="none"){
			$(".content").css("margin-left","30px");
			$(".lnbWrap").css("margin-left","0");
			$(".lnbWrap").css("background","transparent");
			$(".lnbWrap").css("z-index","0");
			$(".lnbcont").css("width","13px");
			$(this).removeClass("btn_fold");
			$(this).addClass("btn_fold_on");
		}else{
			$(".content").css("margin-left","");
			$(".lnbWrap").css("margin-left","");
			$(".lnbWrap").css("background","#fff");
			$(".lnbWrap").css("z-index","");
			$(".lnbcont").css("width","");
			$(this).removeClass("btn_fold_on");
			$(this).addClass("btn_fold");
		};
		
		$(window).trigger('resize');
	});
});
</script>

   <!-- Footer -->
    <div id="footer">
        <div class="line"></div>
            
        <div class="copy" style="text-align:center;display:none;">
        	
        	<%-- 
        	Copyright(C) ionsoft Co.,Ltd 
        	<c:if test="${!empty requestScope.rmap  }">
	        	 <div style="margin: 0px 10px; text-align: left;">
		        		Auth : ${requestScope.rmap.param.in_all_authrcd }<br/>
		        		User : ${requestScope.rmap.param.in_all_empno } (${requestScope.rmap.param.in_all_empnm })<br/>
		        		Brch : ${requestScope.rmap.param.in_all_brchnm } (${requestScope.rmap.param.in_all_brchcd })<br/>
		        		Path : ${requestScope.rmap.param.in_all_request_url } <br/>
		        		Jsp : <%=request.getRequestURI()%> <br/>
		        </div> 
        	</c:if>
          	--%>
          	
        </div>
    </div><!-- //Footer-->  
	
	<form id="hiddenForm0" name="hiddenForm0" method="post" target="hiddenFrame0"></form>
	<iframe id="hiddenFrame0" name="hiddenFrame0" style="display:none;"></iframe>
	
	
	<div id="loadingUi" class="loding">
		<div class="bg"></div>
		<span></span>
	</div>