package egovframework.konet.prodphoto.mapper;

import java.util.List;
import java.util.Map;

import org.egovframe.rte.psl.dataaccess.mapper.Mapper;

/** 상품코드 사진 (2026-12-22) — SQL = sqlmap/mapper/ProdPhoto_SQL.xml · 표 = docs/sql/20261222_prod_photo.sql */
@Mapper("ProdPhotoMapper")
public interface ProdPhotoMapper {
	int countProdCd(Map<String, Object> p);
	List<Map<String, Object>> selectProdPhotoList(Map<String, Object> p);
	Map<String, Object> selectProdPhotoImg(Map<String, Object> p);
	Map<String, Object> selectProdPhotoThumb(Map<String, Object> p);
	int updateProdPhoto(Map<String, Object> p);
	int insertProdPhoto(Map<String, Object> p);
	int deleteProdPhoto(Map<String, Object> p);
	int promoteProdPhoto(Map<String, Object> p);
}
