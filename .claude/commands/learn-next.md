# /learn-next Command

## 命令描述
智能推进学习流程的万能命令。根据当前学习状态自动决定下一步行为。

## 命令格式
```
/learn-next
```

## 核心状态机

```
┌─────────────┐
│  new_step   │──分配任务──> waiting_for_completion
└─────────────┘
       ↑
       │
┌─────────────┐
│  completed  │<──验证通过──┐
└─────────────┘            │
       ↑                   │
       │                   │
┌──────────────────┐  ┌────────────────┐
│ waiting_for_     │  │  verifying_    │
│ completion       │──│  understanding │
└──────────────────┘  └────────────────┘
       ↑                   │
       │                   │ 验证失败
       └───────────────────┘
          需要补充理解
```

## 执行逻辑

1. **读取当前状态**
   ```json
   // 从 ~/learning-sessions/current-topic.json 获取活跃主题
   // 从 ~/learning-sessions/<topic>/progress.json 获取进度
   ```

2. **根据状态执行不同行为**

### 状态：new_step（新步骤开始）
```markdown
📚 **第N步：[步骤标题]**

**学习目标**：[具体目标描述]

**学习任务**：
1. [任务1]
2. [任务2]

**学习资源**：
- [资源链接或说明]

预计用时：[X]分钟

完成任务后使用 `/learn-next` 继续。有问题随时提问！
```

### 状态：waiting_for_completion（等待完成）
```markdown
⏳ **继续当前任务**

你正在进行：[当前任务描述]

如果已完成，请告诉我你的理解和收获，我会为你验证并引导下一步。
如果需要帮助，直接提出你的问题。

使用 `/learn-next` 提交你的学习成果。
```

### 状态：verifying_understanding（验证理解）
```markdown
✅ **验证理解**

让我通过几个问题来确认你的掌握程度：

● **Learn by Doing**
**Context**: 你刚完成了[主题]的学习
**Your Task**: [具体的验证任务或问题]
**Guidance**: [提示和思考方向]
```

### 状态：understanding_insufficient（理解不足）
```markdown
💡 **补充说明**

让我帮你更好地理解这个概念：

[详细解释]

[举例说明]

理解后请使用 `/learn-next` 继续。
```

### 状态：step_completed（步骤完成）
```markdown
🎉 **第N步完成！**

很好！你已经掌握了[知识点]。

**关键收获**：
- [要点1]
- [要点2]

---

准备进入下一步...
[自动触发 new_step 状态]
```

### 状态：all_completed（全部完成）
```markdown
🏆 **恭喜！完成「[主题]」学习**

## 📊 学习统计
- 总用时：[X]小时[Y]分钟
- 完成步骤：[N]/[N]
- 回答问题：[正确/总数]

## 🎯 核心收获
[AI总结的关键学习成果]

## 📝 学习记录已保存
你的完整学习记录保存在：
`~/learning-sessions/[topic]/`

## 🚀 推荐下一步
基于你的学习，建议接下来可以：
1. [推荐主题1]
2. [推荐主题2]

使用 `/learn-start <新主题>` 开始新的学习旅程！
```

## 智能行为判断

当用户输入 `/learn-next` 后面跟随文本时，智能识别意图：

```typescript
function handleLearnNext(userInput?: string) {
  if (!userInput) {
    // 标准流程推进
    return proceedWithCurrentState();
  }
  
  // 智能识别用户意图
  if (isUnderstandingSubmission(userInput)) {
    // 用户提交了理解内容
    return verifyUnderstanding(userInput);
  } else if (isQuestion(userInput)) {
    // 用户在提问
    return answerQuestionInContext(userInput);
  } else {
    // 其他输入作为学习笔记记录
    recordLearningNote(userInput);
    return proceedWithCurrentState();
  }
}
```

## 错误处理

- **无活跃会话**：提示使用 `/learn-start <topic>` 开始
- **文件读取失败**：尝试恢复或重建
- **状态异常**：重置到最近的有效状态

## 进度更新

每次 `/learn-next` 执行后自动：
1. 更新 `progress.json` 中的状态
2. 记录时间戳和用时
3. 追加学习日志到 `learning-log.md`
4. 保存用户的问答记录