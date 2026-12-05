package egovframework.ionsoft.co.kr.cmm.util;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import javax.servlet.ServletOutputStream;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import egovframework.ionsoft.co.kr.cmm.EgovFileDownloadUtil;
import egovframework.ionsoft.co.kr.cmm.EgovFileUploadUtil;

public class FileUtil {
	
	
	public static void createFile(String fileContent, String fileName) throws IOException{
		
		File path = new File(fileName);
		
		// 디렉토리 생성
		if (! path.getParentFile().exists()) {
			path.getParentFile().mkdirs();
		}
		
		try {
			FileOutputStream fop = new FileOutputStream(fileName);
			byte[] len = fileContent.getBytes();
			fop.write(len);
			fop.flush();
			fop.close();
		} catch (FileNotFoundException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		
	}
	
	public static void deleteFolder(String folderName){
		
		try {
			
			File temp = new File(folderName);			
			File[] a = temp.listFiles();			
			for(int i=0; i<a.length; i++){
				a[i].delete();
			}			
			temp.delete();
			
		} catch(Exception e){
			e.printStackTrace();
		}
	}

	
	public static void zipFile(List<String> arrZip, String zipFileName) throws Exception{
		
		try {
			
			FileOutputStream fos = new FileOutputStream(zipFileName);
			ZipOutputStream zos = new ZipOutputStream(fos);
			
			for(int i=0; i<arrZip.size(); i++){
				File file = new File(arrZip.get(i));
				zos.putNextEntry(new ZipEntry(file.getName()));
				
				byte[] bytes = Files.readAllBytes(Paths.get(arrZip.get(i)));
						
				zos.write(bytes, 0, bytes.length);
			}
			
			zos.closeEntry();
			zos.close();
			
		} catch (FileNotFoundException ex){
			System.err.format("Not exists" + ex);
		} catch (IOException ex){
			System.err.println("I/O error :" + ex);
		}
	}
	
	public static void downFile(String fileName, HttpServletResponse response) throws Exception{
		
		File file = new File(fileName);
		fileName = URLEncoder.encode(file.getName(), "utf-8");
		
		response.setContentType("application/octet-stream");
		response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\";");
		response.setHeader("Content-Transfer-Encoding", "binary");
		response.setHeader("Pragma", "no-cache");
		response.setHeader("Expires", "0");
		
		FileInputStream fis = new FileInputStream(file);
		BufferedInputStream bis = new BufferedInputStream(fis);
		ServletOutputStream so = response.getOutputStream();
		BufferedOutputStream bos = new BufferedOutputStream(so);
		
		byte[] data = new byte[2048];
		int input = 0;
		while((input = bis.read(data))!=-1){
			bos.write(data, 0, input);
			bos.flush();
		}
		
		if(bos != null) bos.close();
		if(bis != null) bis.close();
		if(so != null) so.close();
		if(fis != null) fis.close();		
	}

}
