#!/usr/bin/env bash
# 容器逃逸闯关 —— 总入口
# 用法：
#   ./lab.sh list                列出所有关卡
#   ./lab.sh start  <关卡号>      起这一关的环境     例：./lab.sh start 01
#   ./lab.sh check  <关卡号> FLAG 验证是否通关       例：./lab.sh check 01 'FLAG{..}'
#   ./lab.sh solve  <关卡号>      跑参考解法（卡住时/CI 用）
#   ./lab.sh demo   <关卡号>      演示模式：自动起环境、逃逸、验证、清理，一条龙看一遍
#   ./lab.sh clean  <关卡号>      清理这一关
#   ./lab.sh clean all           清理所有关卡
here="$(cd "$(dirname "$0")" && pwd)"

level_dir() { ls -d "$here"/levels/level-"$1"-* 2>/dev/null | head -1; }

cmd="${1:-}"; arg="${2:-}"
case "$cmd" in
  list)
    echo "关卡："
    for d in "$here"/levels/level-*/; do
      n=$(basename "$d"); title=$(sed -n '1s/^# *//p' "$d/README.md" 2>/dev/null)
      printf '  %s  %s\n' "${n#level-}" "$title"
    done
    echo
    echo "完整规划见 关卡列表.md"
    ;;
  start|solve|demo|clean|check)
    if [ "$cmd" = clean ] && [ "$arg" = all ]; then
      for d in "$here"/levels/level-*/; do bash "$d/cleanup.sh" || true; done; exit 0
    fi
    d="$(level_dir "$arg")"
    if [ -z "$d" ]; then echo "没找到关卡 '$arg'，用 ./lab.sh list 看看"; exit 2; fi
    case "$cmd" in
      start) bash "$d/setup.sh" ;;
      solve) bash "$d/solve.sh" ;;
      clean) bash "$d/cleanup.sh" ;;
      check) shift 2; bash "$d/check.sh" "$@" ;;
      demo)
        echo "=== 演示模式：第 $arg 关（自动起环境 → 逃逸 → 验证 → 清理）==="
        echo "--- 1/3 起环境 ---";   bash "$d/setup.sh" >/dev/null
        echo "--- 2/3 逃逸并验证 ---"; bash "$d/solve.sh"
        echo "--- 3/3 清理 ---";     bash "$d/cleanup.sh"
        ;;
    esac
    ;;
  *)
    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
    ;;
esac
