import { createApp, ref } from 'https://cdn.jsdelivr.net/npm/vue@3.2.47/dist/vue.esm-browser.prod.js';

export default function createTodoPopup({ item, closeAjaxDialog, makeid }) {
  return createApp({
    setup() {
      const todoList = ref(item?.todos || []);
      const errors = ref({});
      const newTodo = ref({ TITLE: '', DESCRIPTION: '', STATUS: 'PENDING' });

      todoList.value.forEach(todo => {
        errors.value[todo.TODO_UID] = {
          TITLE: '',
          DESCRIPTION: ''
        };
      });

      const addTodo = () => {
        const newId = makeid(16);
        todoList.value.push({
          TODO_UID: newId,
          TITLE: newTodo.value.TITLE,
          DESCRIPTION: newTodo.value.DESCRIPTION,
          STATUS: newTodo.value.STATUS,
          ROW_STATUS: 'inserted'
        });
        errors.value[newId] = { TITLE: '', DESCRIPTION: '' };
        newTodo.value = { TITLE: '', DESCRIPTION: '', STATUS: 'PENDING' };
      };

      const deleteSelected = () => {
        todoList.value = todoList.value.filter(todo => {
          if (todo.SELECTED && todo.ROW_STATUS === 'inserted') {
            return false;
          }
          if (todo.SELECTED) {
            todo.ROW_STATUS = 'deleted';
          }
          return true;
        });
      };

      const showSaveConfirmation = () => {
        let isValid = true;
        todoList.value.forEach(todo => {
          errors.value[todo.TODO_UID] = {
            TITLE: todo.TITLE ? '' : '제목을 입력해주세요.',
            DESCRIPTION: todo.DESCRIPTION ? '' : '설명을 입력해주세요.'
          };
          if (Object.values(errors.value[todo.TODO_UID]).some(error => error)) {
            isValid = false;
          }
        });

        if (!isValid) {
          alert('모든 필드를 입력해주세요.');
          return;
        }

        const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
        modal.show();
      };

      const saveTodos = () => {
        $.ajax({
          url: '/pms/save/todo.do',
          method: 'POST',
          data: JSON.stringify({ itemId: item.ID, todos: todoList.value }),
          contentType: 'application/json',
          success: () => {
            const successModal = new bootstrap.Modal(document.getElementById('saveSuccessModal'));
            successModal.show();
            closeAjaxDialog();
          },
          error: (err) => {
            console.error('할 일 저장 실패:', err);
            alert('할 일 저장에 실패했습니다.');
          }
        });
      };

      const cancelPopup = () => {
        closeAjaxDialog();
      };

      return {
        todoList,
        newTodo,
        errors,
        addTodo,
        deleteSelected,
        showSaveConfirmation,
        saveTodos,
        cancelPopup
      };
    }
  });
}