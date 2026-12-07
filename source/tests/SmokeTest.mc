import Toybox.Lang;
import Toybox.Test;

(:test)
function testSmoke(logger as Test.Logger) as Boolean {
    Test.assertEqual(1 + 1, 2);
    return true;
}
