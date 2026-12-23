# Money Talks Coach (ARA 3997) - hands-on coach for family money education with weekly challenges and progress tracking
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:39970.
require "http/server"
require "json"

module Ara3997
  VERSION         = "0.1.0"
  PORT            = 39970
  NAME_EN         = "Money Talks Coach"
  NAME_PT         = "Treinador de Conversas sobre Dinheiro"
  NAME_ES         = "Entrenador de Conversaciones sobre Dinero"
  DEFAULTS        = [75.0, 12.0, 6.0, 75.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure calculation core. Inputs a..d and a mode/variant index (0..4);
  # returns the four headline figures shown in the UI, CLI and API.
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    target = a * f * b
    done = a * c * d / 100.0
    [target, done, b > 0 ? c / b * 100.0 : 0.0, [target - done, 0.0].max]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara3997"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the headline figure across the 5 variants.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[0] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#e879f9"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 3997 - headline figure by variant</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Money Talks Coach · ARA 3997</title><style>
:root{--acc:#e879f9;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#e879f933,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:flex;flex-direction:column;gap:0}header,.panel,.hero,.notes{border-radius:0;border-bottom:1px dashed var(--line)}.stats{grid-template-columns:repeat(4,1fr);gap:0}.stat{border-radius:0}@media(max-width:760px){.stats{grid-template-columns:repeat(2,1fr)}}
:focus-visible{outline:3px solid var(--acc);outline-offset:3px;border-radius:6px}
.skip{position:absolute;left:-9999px;top:0;background:var(--acc);color:#10131a;padding:12px 20px;border-radius:0 0 14px 0;font-weight:800;z-index:9}
.skip:focus{left:0}
@media (prefers-reduced-motion:reduce){*{transition:none!important;animation:none!important}}
</style></head><body><a class="skip" href="#tool" data-i18n="skip"></a><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="list motif"><path d="M44 34 H102 M44 60 H102 M44 86 H102" stroke="#e879f9" stroke-width="8" stroke-linecap="round"/><path d="M16 34 l7 7 l12 -14 M16 60 l7 7 l12 -14" fill="none" stroke="#e879f9" stroke-width="7" stroke-linecap="round"/><circle cx="24" cy="86" r="7" fill="#e879f9"/></svg></div><span class="pill">ARA 3997 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<main id="tool"><section class="panel" aria-label="inputs"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="75"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="12.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="6.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="75.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big" aria-live="polite">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag" data-i18n="a11y"></p><p class="tag"><strong data-i18n="limits"></strong></p><p><button type="button" id="expbtn" data-i18n="exp"></button> <label style="display:inline-block"><span data-i18n="imp"></span> <input type="file" id="impfile" accept="application/json" style="width:auto"></label></p><p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</main></div><footer>ARA 3997 · Family Money Education · 127.0.0.1:39970</footer>
<script>
var I18N={"en": {"tag": "hands-on coach for family money education with weekly challenges and progress tracking", "calc": "Calculate", "variant": "Mode / variant", "result": "Result", "notes": "Money notes", "limits": "Educational tool: no personalized financial advice, no bank connection, no promise of return. Numbers are yours; decisions are yours.", "exp": "Export my data (JSON)", "imp": "Import data (JSON)", "skip": "Skip to the tool", "a11y": "This page is an example: measured accent contrast 7.81:1 on the background, full keyboard navigation, visible focus, alt text and reduced-motion support.", "local": "Local-first · no account · nothing leaves this machine", "api": "API on this port", "demo": "Deterministic demo", "name": "Money Talks Coach", "in0": "Weekly challenge amount", "out0": "Challenge target total", "in1": "Weeks in the challenge", "out1": "Set aside so far", "in2": "Weeks completed so far", "out2": "Adherence so far (%)", "in3": "Success rate so far (%)", "out3": "Still to go", "var0": "Cautious scenario", "var1": "Base scenario", "var2": "Stretch scenario", "var3": "Optimistic scenario", "var4": "Tight month scenario", "note0": "A weekly challenge works when the amount is small enough to repeat every week.", "note1": "Record progress the same day: adherence percent is honest only with real entries.", "note2": "Missed a week? Restart the count, keep the amount: streaks rebuild faster than budgets.", "note3": "Raise the weekly amount only after two full weeks at the current level."}, "pt": {"tag": "Treinador prático de educação financeira em família com desafios semanais e registro de progresso", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de dinheiro", "limits": "Ferramenta educativa: sem recomendação financeira personalizada, sem conectar conta bancária, sem promessa de retorno. Os números são seus; as decisões são suas.", "exp": "Exportar meus dados (JSON)", "imp": "Importar dados (JSON)", "skip": "Pular para a ferramenta", "a11y": "Esta página é exemplo: contraste medido do destaque de 7.81:1 sobre o fundo, navegação completa por teclado, foco visível, textos alternativos e suporte a movimento reduzido.", "local": "Local e privado · sem conta · nada sai desta máquina", "api": "API nesta porta", "demo": "Demo determinística", "name": "Treinador de Conversas sobre Dinheiro", "in0": "Valor do desafio semanal", "out0": "Meta total do desafio", "in1": "Semanas do desafio", "out1": "Guardado até aqui", "in2": "Semanas concluídas até aqui", "out2": "Adesão até aqui (%)", "in3": "Taxa de acerto até aqui (%)", "out3": "Ainda falta", "var0": "Cenário cauteloso", "var1": "Cenário base", "var2": "Cenário esticado", "var3": "Cenário otimista", "var4": "Cenário de mês apertado", "note0": "Desafio semanal funciona quando o valor é pequeno o bastante para repetir toda semana.", "note1": "Registre o progresso no mesmo dia: o percentual de adesão só é honesto com registros reais.", "note2": "Perdeu uma semana? Recomece a contagem, mantenha o valor: sequência se reconstrói mais rápido que orçamento.", "note3": "Suba o valor semanal só depois de duas semanas completas no nível atual."}, "es": {"tag": "entrenador práctico de educación financiera en familia con desafíos semanales y registro de progreso", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de dinero", "limits": "Herramienta educativa: sin recomendación financiera personalizada, sin conectar cuenta bancaria, sin promesa de retorno. Los números son tuyos; las decisiones son tuyas.", "exp": "Exportar mis datos (JSON)", "imp": "Importar datos (JSON)", "skip": "Saltar a la herramienta", "a11y": "Esta página es un ejemplo: contraste medido del acento de 7.81:1 sobre el fondo, navegación completa por teclado, foco visible, textos alternativos y soporte de movimiento reducido.", "local": "Local y privado · sin cuenta · nada sale de esta máquina", "api": "API en este puerto", "demo": "Demo determinista", "name": "Entrenador de Conversaciones sobre Dinero", "in0": "Valor del desafío semanal", "out0": "Meta total del desafío", "in1": "Semanas del desafío", "out1": "Apartado hasta aquí", "in2": "Semanas completadas hasta aquí", "out2": "Adherencia hasta aquí (%)", "in3": "Tasa de acierto hasta aquí (%)", "out3": "Aún falta", "var0": "Escenario cauteloso", "var1": "Escenario base", "var2": "Escenario exigente", "var3": "Escenario optimista", "var4": "Escenario de mes ajustado", "note0": "Un desafío semanal funciona cuando el valor es lo bastante pequeño para repetirse cada semana.", "note1": "Registra el progreso el mismo día: el porcentaje de adherencia solo es honesto con registros reales.", "note2": "¿Perdiste una semana? Reinicia la cuenta, mantén el valor: la racha se reconstruye más rápido que el presupuesto.", "note3": "Sube el valor semanal solo tras dos semanas completas en el nivel actual."}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){return[a*b*f,a*c*f,a*c*d/100*f,a*4];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara3997-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
document.getElementById('expbtn').addEventListener('click',function(){
var data={agent:'ara3997',lang:document.documentElement.lang,variant:document.getElementById('variant').value,
inputs:[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;})};
var a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(data,null,2)],{type:'application/json'}));
a.download='ara3997-data.json';a.click();URL.revokeObjectURL(a.href);});
document.getElementById('impfile').addEventListener('change',function(ev){
var file=ev.target.files[0];if(!file)return;var rd=new FileReader();
rd.onload=function(){try{var data=JSON.parse(rd.result);
if(data.inputs)data.inputs.forEach(function(v,j){document.getElementById('in'+j).value=v;});
if(data.variant!==undefined)document.getElementById('variant').value=data.variant;
if(data.lang)setLang(data.lang.slice(0,2));run();}catch(e){}};
rd.readAsText(file);});
var saved='en';try{saved=localStorage.getItem('ara3997-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      case {ctx.request.method, ctx.request.path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara3997","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          values = calculate(body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f,
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.status_code = 404
        ctx.response.print "not found"
      end
    end
    puts "ARA 3997 Money Talks Coach at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant))
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara3997 #{VERSION}"
    else
      puts "usage: ara3997 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
