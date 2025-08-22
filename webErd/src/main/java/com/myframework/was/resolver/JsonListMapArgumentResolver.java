package com.myframework.was.resolver;

import java.io.BufferedReader;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.springframework.core.MethodParameter;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.web.bind.support.WebDataBinderFactory;
import org.springframework.web.context.request.NativeWebRequest;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.method.support.ModelAndViewContainer;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.myframework.was.param.JsonListMap;

import jakarta.servlet.http.HttpServletRequest;

public class JsonListMapArgumentResolver implements HandlerMethodArgumentResolver {
    private final ObjectMapper objectMapper;

    public JsonListMapArgumentResolver(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    @Override
    public boolean supportsParameter(MethodParameter parameter) {
        // @JsonListMap 어노테이션이 있고, 파라미터 타입이 List<Map<String, Object>>인 경우 지원
        return parameter.hasParameterAnnotation(JsonListMap.class) &&
               parameter.getGenericParameterType() instanceof ParameterizedTypeReference &&
               ((ParameterizedTypeReference) parameter.getGenericParameterType()).getType().equals(List.class);
    }

    @Override
	public
    Object resolveArgument(MethodParameter parameter, ModelAndViewContainer mavContainer,
                                  NativeWebRequest webRequest, WebDataBinderFactory binderFactory) throws Exception {
        JsonListMap annotation = parameter.getParameterAnnotation(JsonListMap.class);
        if (annotation == null) {
            return null;
        }

        String key = annotation.value(); // 어노테이션의 value (예: "developers")
        HttpServletRequest request = (HttpServletRequest) webRequest.getNativeRequest();

        // 요청 요청 본문 읽기
        StringBuilder jsonBody = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                jsonBody.append(line);
            }
        } catch (IOException e) {
            throw new RuntimeException("Failed to read request body", e);
        }

        if (jsonBody.length() == 0) {
            return new ArrayList<>(); // 빈 리스트 반환
        }

        try {
            // JSON을 Map<String, Object>로 파싱
            Map<String, Object> jsonMap = objectMapper.readValue(jsonBody.toString(), new TypeReference<Map<String, Object>>() {});
            // 지정된 키(예: "developers")의 값 가져오기
            Object value = jsonMap.get(key);
            if (value instanceof List) {
                // List<Map<String, Object>>로 캐스팅
                return new ArrayList<>((List<Map<String, Object>>) value);
            }
            return new ArrayList<>(); // 키가 없거나 List가 아닌 경우 빈 리스트
        } catch (IOException e) {
            throw new RuntimeException("Failed to parse JSON body", e);
        }
    }
}