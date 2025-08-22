<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content"  data-width="1200px" data-height="800px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">SR 관리</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body">
        <div class="drop-zone"
             @dragover.prevent="handleDragOver"
             @dragleave.prevent="handleDragLeave"
             @drop.prevent="handleDrop"
             @paste="handlePaste"
             :class="{ dragover: isDragging }">
            <p>SR관련 이미지를 여기에 드래그 앤 드롭하거나 붙여넣기하세요.</p>
        </div>
        <input type="file" 
               accept="image/*" 
               multiple 
               style="display: none" 
               ref="fileInput"
               @change="handleFileSelect">
        <div class="preview-container">
            <div v-for="(image, index) in images" 
                 :key="index" 
                 class="preview-item">
                <img :src="image" 
                     class="preview-image"
                     alt="Preview">
                <button class="delete-button" 
                        @click="deleteImage(index)">X</button>
            </div>
        </div>
        <p v-if="error['IMAGE']" class="error-message">{{ error['IMAGE'] }}</p>
    </div>
</div>
