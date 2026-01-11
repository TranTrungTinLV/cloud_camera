//import android.os.Build
//import android.util.Log
//import androidx.annotation.RequiresApi
//import org.json.JSONObject
//
////@RequiresApi(Build.VERSION_CODES.S)
//private fun deepDump(obj: Any?, depth: Int = 0, maxDepth: Int = 3, seen: MutableSet<Int> = mutableSetOf()): Any? {
//    if (obj == null) return JSONObject.NULL
//    if (depth > maxDepth) return "...depth-limit..."
//    val id = System.identityHashCode(obj)
//    if (!obj.javaClass.isPrimitive && !obj.javaClass.name.startsWith("java.lang.") && !seen.add(id)) {
//        return "...cycle..."
//    }
//
//    return when (obj) {
//        is Collection<*> -> obj.map { deepDump(it, depth + 1, maxDepth, seen) }
//        is Map<*, *> -> obj.mapValues { deepDump(it.value, depth + 1, maxDepth, seen) }
//        else -> {
//            val cls = obj.javaClass
//            if (cls.packageName.startsWith("java.") || cls.isEnum) return obj.toString()
//            val json = JSONObject()
//            json.put("__class", cls.name)
//            cls.declaredFields.forEach { f ->
//                try {
//                    f.isAccessible = true
//                    json.put(f.name, deepDump(f.get(obj), depth + 1, maxDepth, seen))
//                } catch (_: Throwable) { }
//            }
//            json
//        }
//    }
//}
//
////@RequiresApi(Build.VERSION_CODES.S)
//fun logFullObject(tag: String, label: String, obj: Any?) {
//    val json = deepDump(obj)
//    Log.d(tag, "$label:\n${(json as? JSONObject)?.toString(2) ?: json.toString()}")
//}
//
// fun logBig(tag: String, msg: String) {
//    if (msg.length <= 3500) {
//        Log.d(tag, msg)
//        return
//    }
//    var start = 0
//    val end = msg.length
//    while (start < end) {
//        val next = (start + 3500).coerceAtMost(end)
//        Log.d(tag, msg.substring(start, next))
//        start = next
//    }
//}