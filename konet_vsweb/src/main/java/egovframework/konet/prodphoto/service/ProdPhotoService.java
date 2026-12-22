package egovframework.konet.prodphoto.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;

import org.springframework.stereotype.Service;

import egovframework.konet.prodphoto.mapper.ProdPhotoMapper;

/**
 * 상품코드 사진 (2026-12-22 사용자 「상품코드에 상품사진을」 → 「코드당 최대 2장」 → 「이대로 만들어줘」)
 *
 * · 상품코드 한 개에 최대 2장 — 차례 1 = 대표(목록의 작은 그림) · 2 = 추가. 표(TBL_PROD_PHOTO)의 CHECK·UNIQUE 가 한 번 더 막는다.
 * · 사진은 화면이 줄인 JPEG 만 받는다(긴 변 1000px · 원본 없음). 사진함과 달리 «지우지 않는다».
 * · 저장 = 그 자리에 있으면 고치고(update) 없으면 넣는다(insert) — 트랜잭션을 걸지 않아도 중간에 끊겨 사진이 사라지는 일이 없다.
 */
@Service("ProdPhotoService")
public class ProdPhotoService {

	/** 한 장 상한(줄인 JPEG) — 화면이 1000px 로 줄이면 보통 0.05~0.2MB. 운영 nginx 요청 한도(1MB) 안쪽으로 잡는다 */
	public static final int MAX_IMG_BYTES = 600 * 1024;
	public static final int MAX_THUMB_BYTES = 100 * 1024;

	@Resource(name = "ProdPhotoMapper")
	private ProdPhotoMapper mapper;

	private static Map<String, Object> key(String compCd, String prodCd) {
		Map<String, Object> p = new HashMap<String, Object>();
		p.put("compCd", compCd); p.put("prodCd", prodCd);
		return p;
	}

	public boolean prodExists(String compCd, String prodCd) { return mapper.countProdCd(key(compCd, prodCd)) > 0; }

	/** 사진 정보(그림 제외). prodCd 가 비면 회사 전체 */
	public List<Map<String, Object>> list(String compCd, String prodCd) { return mapper.selectProdPhotoList(key(compCd, prodCd)); }

	public Map<String, Object> img(String compCd, long photoSeq, boolean thumb) {
		Map<String, Object> p = new HashMap<String, Object>();
		p.put("compCd", compCd); p.put("photoSeq", photoSeq);
		return thumb ? mapper.selectProdPhotoThumb(p) : mapper.selectProdPhotoImg(p);
	}

	/** 그 자리에 저장 — p : compCd · prodCd · sortNo(1|2) · fileNm · imgW · imgH · imgBytes · img · thumb · regUser */
	public void save(Map<String, Object> p) {
		if (mapper.updateProdPhoto(p) == 0) mapper.insertProdPhoto(p);
	}

	/** 한 장 지우기 — 대표(1)를 지우면 추가(2)가 대표로 올라온다 */
	public void del(String compCd, String prodCd, int sortNo) {
		Map<String, Object> p = key(compCd, prodCd);
		p.put("sortNo", sortNo);
		mapper.deleteProdPhoto(p);
		if (sortNo == 1) mapper.promoteProdPhoto(p);
	}
}
