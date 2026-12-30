package app.absentmotion.ui.home

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import app.absentmotion.ui.theme.Am

@Composable
internal fun VeloHero(onNew: () -> Unit, onTemplates: () -> Unit, onTools: (() -> Unit)?) {
    Column(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        Column(
            Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp))
                .background(Brush.linearGradient(listOf(Color(0xFF2A0F5C), Color(0xFF5B1FC4))))
                .drawBehind {
                    // the folded ribbon on the right side of the card
                    val w = size.width
                    val h = size.height
                    drawPath(Path().apply { moveTo(w * 0.64f, h); quadraticTo(w * 0.72f, h * 0.35f, w, 0f); lineTo(w, h * 0.45f); quadraticTo(w * 0.82f, h * 0.65f, w * 0.78f, h); close() }, Color(0x668B3DFF))
                    drawPath(Path().apply { moveTo(w * 0.78f, h); quadraticTo(w * 0.74f, h * 0.55f, w * 0.66f, h * 0.3f); quadraticTo(w * 0.9f, h * 0.55f, w * 0.92f, h); close() }, Color(0x55B68CFF))
                }
                .padding(16.dp),
        ) {
            Text("Create something amazing", color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
            Text("Start editing with VeloFx", color = Color(0xFFD9C4FF), fontSize = 13.sp)
            Spacer(Modifier.height(14.dp))
            Text(
                "New project",
                Modifier.clip(RoundedCornerShape(50)).background(Color.White).clickable(onClick = onNew).padding(horizontal = 20.dp, vertical = 12.dp),
                color = Color(0xFF12081F), fontSize = 14.sp, fontWeight = FontWeight.SemiBold,
            )
        }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            QuickTile("Templates", Modifier.weight(1f), onTemplates)
            if (onTools != null) QuickTile("Tools", Modifier.weight(1f), onTools)
        }
    }
}

@Composable
private fun QuickTile(label: String, modifier: Modifier, onClick: () -> Unit) {
    Box(modifier.clip(RoundedCornerShape(14.dp)).background(Am.Card).clickable(onClick = onClick).padding(vertical = 14.dp), contentAlignment = Alignment.Center) {
        Text(label, color = Am.HomeInk, fontSize = 14.sp, fontWeight = FontWeight.Medium)
    }
}
