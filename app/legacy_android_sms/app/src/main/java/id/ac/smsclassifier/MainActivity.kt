package id.ac.smsclassifier

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import org.json.JSONObject
import kotlin.math.exp
import kotlin.math.sqrt

private const val NB = "Multinomial Naive Bayes"
private const val LR = "Logistic Regression"

private val Ink = Color(0xFF172A25)
private val Muted = Color(0xFF66756F)
private val Canvas = Color(0xFFF4F7F5)
private val Green = Color(0xFF146B55)
private val GreenPale = Color(0xFFE6F3EE)
private val Border = Color(0xFFE1E8E4)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val classifier = SmsClassifier(assets.open("sms_models.json").bufferedReader().use { it.readText() })
        setContent {
            MaterialTheme {
                var message by remember { mutableStateOf("") }
                var model by remember { mutableStateOf(NB) }
                var result by remember { mutableStateOf<Prediction?>(null) }
                var notice by remember { mutableStateOf<String?>(null) }

                Surface(modifier = Modifier.fillMaxSize(), color = Canvas) {
                    Column(
                        modifier = Modifier.fillMaxSize()
                            .verticalScroll(rememberScrollState())
                            .padding(horizontal = 20.dp, vertical = 18.dp),
                        verticalArrangement = Arrangement.spacedBy(18.dp)
                    ) {
                        AppBrand()
                        HeroCard()

                        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            SectionHeading("Periksa pesan", "Pilih model, lalu tempel isi SMS.")
                            Card(
                                shape = RoundedCornerShape(24.dp),
                                colors = CardDefaults.cardColors(containerColor = Color.White),
                                border = BorderStroke(1.dp, Border),
                                elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
                            ) {
                                Column(
                                    Modifier.fillMaxWidth().padding(18.dp),
                                    verticalArrangement = Arrangement.spacedBy(14.dp)
                                ) {
                                    Text("MODEL ANALISIS", style = MaterialTheme.typography.labelMedium,
                                        color = Muted, fontWeight = FontWeight.Bold)
                                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                        ModelChoice("Naive Bayes", model == NB, Modifier.weight(1f)) {
                                            model = NB; result = null; notice = null
                                        }
                                        ModelChoice("Logistic Regression", model == LR, Modifier.weight(1f)) {
                                            model = LR; result = null; notice = null
                                        }
                                    }
                                    Column(verticalArrangement = Arrangement.spacedBy(7.dp)) {
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text("Isi pesan SMS", style = MaterialTheme.typography.titleSmall,
                                                color = Ink, fontWeight = FontWeight.SemiBold)
                                            Spacer(Modifier.weight(1f))
                                            Text("${message.length} karakter", style = MaterialTheme.typography.labelSmall, color = Muted)
                                        }
                                        OutlinedTextField(
                                            value = message,
                                            onValueChange = { message = it; result = null; notice = null },
                                            modifier = Modifier.fillMaxWidth(),
                                            placeholder = { Text("Contoh: Akun Anda akan diblokir...") },
                                            minLines = 5,
                                            maxLines = 8,
                                            shape = RoundedCornerShape(16.dp),
                                            colors = OutlinedTextFieldDefaults.colors(
                                                focusedBorderColor = Green,
                                                unfocusedBorderColor = Border,
                                                focusedLabelColor = Green,
                                                cursorColor = Green
                                            )
                                        )
                                    }
                                    Button(
                                        onClick = {
                                            result = classifier.predict(message, model)
                                            notice = if (result == null)
                                                "Teks belum memiliki kata yang dikenali model. Coba tempel isi pesan yang lebih lengkap."
                                            else null
                                        },
                                        modifier = Modifier.fillMaxWidth().height(54.dp),
                                        enabled = message.isNotBlank(),
                                        shape = RoundedCornerShape(16.dp),
                                        colors = ButtonDefaults.buttonColors(containerColor = Green, disabledContainerColor = Color(0xFFB9C8C2))
                                    ) {
                                        Text("Analisis pesan", fontWeight = FontWeight.Bold)
                                    }
                                }
                            }
                        }

                        notice?.let { NoticeCard(it) }
                        result?.let { ResultCard(it, model) }
                        PrivacyCard()
                        Text(
                            "Pemeriksaan ini bersifat bantuan awal. Selalu verifikasi pengirim melalui kanal resmi.",
                            modifier = Modifier.fillMaxWidth().padding(horizontal = 4.dp, vertical = 2.dp),
                            style = MaterialTheme.typography.bodySmall,
                            color = Muted
                        )
                    }
                }
            }
        }
    }
}

@androidx.compose.runtime.Composable
private fun AppBrand() {
    Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(vertical = 2.dp)) {
        Box(
            modifier = Modifier.size(42.dp).background(Green, CircleShape),
            contentAlignment = Alignment.Center
        ) {
            Text("S", color = Color.White, fontWeight = FontWeight.ExtraBold, style = MaterialTheme.typography.titleLarge)
        }
        Spacer(Modifier.width(11.dp))
        Column {
            Text("SARING", color = Ink, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.ExtraBold)
            Text("PEMERIKSA PESAN", color = Muted, style = MaterialTheme.typography.labelSmall, fontWeight = FontWeight.SemiBold)
        }
        Spacer(Modifier.weight(1f))
        Surface(shape = RoundedCornerShape(50), color = GreenPale) {
            Text("●  LOKAL", modifier = Modifier.padding(horizontal = 11.dp, vertical = 7.dp),
                style = MaterialTheme.typography.labelSmall, color = Green, fontWeight = FontWeight.Bold)
        }
    }
}

@androidx.compose.runtime.Composable
private fun HeroCard() {
    Card(
        shape = RoundedCornerShape(26.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF173D32)),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
    ) {
        Column(Modifier.fillMaxWidth().padding(22.dp), verticalArrangement = Arrangement.spacedBy(11.dp)) {
            Surface(shape = RoundedCornerShape(50), color = Color(0xFF285748)) {
                Text("ASISTEN KEAMANAN SMS", modifier = Modifier.padding(horizontal = 11.dp, vertical = 6.dp),
                    style = MaterialTheme.typography.labelSmall, color = Color(0xFFD5EEE4), fontWeight = FontWeight.Bold)
            }
            Text("Kenali pesan\nyang mencurigakan.", color = Color.White,
                style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
            Text("Analisis indikasi penipuan, promosi, atau pesan normal dengan model pembelajaran mesin.",
                color = Color(0xFFD0DED8), style = MaterialTheme.typography.bodyMedium)
        }
    }
}

@androidx.compose.runtime.Composable
private fun SectionHeading(title: String, subtitle: String) {
    Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
        Text(title, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold, color = Ink)
        Text(subtitle, style = MaterialTheme.typography.bodyMedium, color = Muted)
    }
}

@androidx.compose.runtime.Composable
private fun ModelChoice(label: String, selected: Boolean, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Surface(
        modifier = modifier.clickable(onClick = onClick),
        shape = RoundedCornerShape(14.dp),
        color = if (selected) GreenPale else Color(0xFFFAFCFB),
        border = BorderStroke(1.dp, if (selected) Green else Border)
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 11.dp, vertical = 13.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Box(Modifier.size(16.dp).background(if (selected) Green else Color.White, CircleShape), contentAlignment = Alignment.Center) {
                if (selected) Box(Modifier.size(6.dp).background(Color.White, CircleShape))
            }
            Text(label, color = if (selected) Green else Ink, style = MaterialTheme.typography.labelMedium,
                fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium)
        }
    }
}

@androidx.compose.runtime.Composable
private fun ResultCard(prediction: Prediction, model: String) {
    val (accent, tint, descriptor) = when (prediction.label) {
        "Penipuan" -> Triple(Color(0xFFB93832), Color(0xFFFFEFED), "Perlu diwaspadai")
        "Promosi" -> Triple(Color(0xFF9A6500), Color(0xFFFFF5D9), "Terindikasi promosi")
        else -> Triple(Green, GreenPale, "Tidak terindikasi berbahaya")
    }
    Card(
        shape = RoundedCornerShape(24.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        border = BorderStroke(1.dp, Border),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
    ) {
        Column(Modifier.fillMaxWidth().padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Box(Modifier.size(44.dp).background(tint, CircleShape), contentAlignment = Alignment.Center) {
                    Text(if (prediction.label == "Penipuan") "!" else if (prediction.label == "Promosi") "%" else "✓",
                        color = accent, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.ExtraBold)
                }
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    Text("HASIL ANALISIS", style = MaterialTheme.typography.labelSmall, color = Muted, fontWeight = FontWeight.Bold)
                    Text(prediction.label, style = MaterialTheme.typography.headlineSmall, color = accent, fontWeight = FontWeight.Bold)
                }
                Surface(shape = RoundedCornerShape(50), color = tint) {
                    Text(descriptor, modifier = Modifier.padding(horizontal = 10.dp, vertical = 7.dp),
                        style = MaterialTheme.typography.labelSmall, color = accent, fontWeight = FontWeight.SemiBold)
                }
            }
            Box(Modifier.fillMaxWidth().height(1.dp).background(Border))
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text("Skor model", color = Ink, style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.SemiBold)
                Spacer(Modifier.weight(1f))
                Text("${"%.1f".format(prediction.score * 100)}%", color = accent,
                    style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            }
            Box(Modifier.fillMaxWidth().height(7.dp).background(tint, RoundedCornerShape(50))) {
                Box(Modifier.fillMaxWidth(prediction.score.toFloat().coerceIn(0f, 1f)).height(7.dp)
                    .background(accent, RoundedCornerShape(50)))
            }
            Text("Skor ini bukan probabilitas terkalibrasi dan tidak menjamin pesan benar atau salah.",
                color = Muted, style = MaterialTheme.typography.bodySmall)
            Text("Model: $model", color = Muted, style = MaterialTheme.typography.labelSmall)
            if (prediction.label == "Penipuan") {
                Surface(shape = RoundedCornerShape(14.dp), color = Color(0xFFFFF5D9)) {
                    Text("Jangan bagikan OTP, kata sandi, uang, atau data pribadi. Verifikasi pengirim melalui kanal resmi.",
                        modifier = Modifier.padding(13.dp), color = Color(0xFF765100), style = MaterialTheme.typography.bodySmall,
                        fontWeight = FontWeight.Medium)
                }
            }
        }
    }
}

@androidx.compose.runtime.Composable
private fun NoticeCard(message: String) {
    Surface(shape = RoundedCornerShape(16.dp), color = Color(0xFFFFF5D9), border = BorderStroke(1.dp, Color(0xFFF0DEAE))) {
        Text(message, modifier = Modifier.fillMaxWidth().padding(15.dp), color = Color(0xFF765100),
            style = MaterialTheme.typography.bodyMedium)
    }
}

@androidx.compose.runtime.Composable
private fun PrivacyCard() {
    Card(shape = RoundedCornerShape(20.dp), colors = CardDefaults.cardColors(containerColor = Color(0xFFEAF1EF))) {
        Row(Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.Top, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            Box(Modifier.size(30.dp).background(Color.White, CircleShape), contentAlignment = Alignment.Center) {
                Text("✓", color = Green, fontWeight = FontWeight.Bold)
            }
            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("Privasi tetap terjaga", color = Ink, style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold)
                Text("Pesan diproses di perangkat ini. Aplikasi tidak membaca SMS otomatis dan tidak mengirim teks ke server.",
                    color = Muted, style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}

private data class Prediction(val label: String, val score: Double)

private class SmsClassifier(json: String) {
    private val root = JSONObject(json)
    private val classes = root.getJSONArray("classOrder").let { array -> List(array.length()) { array.getString(it) } }
    private val vectorizer = root.getJSONObject("vectorizer")
    private val vocabulary = vectorizer.getJSONObject("vocabulary").let { obj ->
        buildMap { val keys = obj.keys(); while (keys.hasNext()) { val key = keys.next(); put(key, obj.getInt(key)) } }
    }
    private val idf = vectorizer.getJSONArray("idf").let { array -> DoubleArray(array.length()) { array.getDouble(it) } }
    private val models = root.getJSONObject("models")

    fun predict(text: String, modelName: String): Prediction? {
        val counts = mutableMapOf<Int, Int>()
        val token = StringBuilder()
        fun finishToken() {
            if (token.codePointCount(0, token.length) >= 2) {
                vocabulary[token.toString()]?.let { index -> counts[index] = (counts[index] ?: 0) + 1 }
            }
            token.setLength(0)
        }
        var offset = 0
        while (offset < text.length) {
            val cp = text.codePointAt(offset)
            if (Character.isLetterOrDigit(cp) || cp == '_'.code) token.appendCodePoint(cp) else finishToken()
            offset += Character.charCount(cp)
        }
        finishToken()

        val weighted = counts.mapValues { (index, count) -> count * idf[index] }
        if (weighted.isEmpty()) return null
        val norm = sqrt(weighted.values.sumOf { it * it })
        val vector = if (norm > 0.0) weighted.mapValues { it.value / norm } else emptyMap()
        val model = models.getJSONObject(modelName)
        val scores = when (model.getString("type")) {
            "multinomial_nb" -> {
                val priors = model.getJSONArray("classLogPrior")
                val logProb = model.getJSONArray("featureLogProb")
                DoubleArray(classes.size) { classIndex ->
                    var score = priors.getDouble(classIndex)
                    val row = logProb.getJSONArray(classIndex)
                    for ((index, value) in vector) score += value * row.getDouble(index)
                    score
                }
            }
            else -> {
                val coefficients = model.getJSONArray("coefficients")
                val intercepts = model.getJSONArray("intercepts")
                DoubleArray(classes.size) { classIndex ->
                    var score = intercepts.getDouble(classIndex)
                    val row = coefficients.getJSONArray(classIndex)
                    for ((index, value) in vector) score += value * row.getDouble(index)
                    score
                }
            }
        }
        val maximum = scores.maxOrNull() ?: 0.0
        val probabilities = scores.map { exp(it - maximum) }
        val total = probabilities.sum().takeIf { it > 0.0 } ?: 1.0
        val winner = probabilities.indices.maxByOrNull { probabilities[it] } ?: 0
        return Prediction(classes[winner], probabilities[winner] / total)
    }
}
