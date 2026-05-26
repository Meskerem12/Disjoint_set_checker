export PATH="/c/Users/V/AppData/Local/Programs/Python/Python312:$PATH"
export PYTHONHOME="C:\\Users\\V\\AppData\\Local\\Programs\\Python\\Python312"

SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
if [ -f $SCRIPT_DIR/mork_ffi/target/release/libmork_ffi.so ]; then
    LD_PRELOAD=$SCRIPT_DIR/mork_ffi/target/release/libmork_ffi.so \
    swipl --stack_limit=8g -q -s $SCRIPT_DIR/src/main.pl -- "$@" mork
else
    swipl --stack_limit=8g -q -s $SCRIPT_DIR/src/main.pl -- "$@"
fi
