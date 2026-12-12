try; import KaimonSlate; catch; error("This is a Kaimon Slate notebook — running it as plain Julia needs the KaimonSlate runtime in this environment. Add it with `import Pkg; Pkg.add(\"KaimonSlate\")`, or open it in Kaimon Slate."); end; KaimonSlate.standalone!(@__MODULE__; dir=@__DIR__)

#%% md id=intro
@md"""
# New Notebook
"""

#%% code id=39e2b3
import WGLMakie
import WGLMakie.Makie
using Casino

#%% code id=1151f0
function craps_app(; capital0::Int = 100, mise0::Int = 10)
    WGLMakie.activate!()

    craps = CrapsGame()
    gamer = CrapsGamer(capital0, mise0)

    n_parties = Ref(0)
    n_wins    = Ref(0)
    log_lines = String[]

    # ---------- état observable ----------
    pts       = Makie.Observable([Makie.Point2f(0, capital0)])
    cols      = Makie.Observable(Any[:gray])
    roll_txt  = Makie.Observable("-")
    res_txt   = Makie.Observable("Choisis ton pari, puis clique sur Lancer")
    res_col   = Makie.Observable(:gray40)
    cap_txt   = Makie.Observable("Capital : $capital0")
    stat_txt  = Makie.Observable("Parties : 0 | Victoires : 0")
    log_txt   = Makie.Observable("")

    figC = Makie.Figure(size = (1200, 700), fontsize = 16)

    # ---------- panneau de gauche : commandes ----------
    ctrl = figC[1, 1] = Makie.GridLayout(tellheight = false)
    Makie.Label(ctrl[1, 1], "CRAPS", fontsize = 32, font = :bold, tellwidth = false)
    Makie.Label(ctrl[2, 1], "Pari", halign = :left, tellwidth = false)
    side_menu = Makie.Menu(ctrl[3, 1], options = ["Pass line", "Don't pass"])
    Makie.Label(ctrl[4, 1], "Pari complémentaire", halign = :left, tellwidth = false)
    opt_menu = Makie.Menu(ctrl[5, 1], options = ["Point seul", "+ Come"])
    Makie.Label(ctrl[6, 1], "Mise", halign = :left, tellwidth = false)
    bet_box = Makie.Textbox(ctrl[7, 1], stored_string = string(mise0),
                      placeholder = "10", validator = Int, width = 220)
    btn_roll  = Makie.Button(ctrl[8, 1], label = "Lancer",
                       buttoncolor = Makie.RGBf(0.04, 0.67, 0.14), labelcolor = :white)
    btn_100   = Makie.Button(ctrl[9, 1], label = "Jouer x100")
    btn_reset = Makie.Button(ctrl[10, 1], label = "Réinitialiser")
    Makie.Label(ctrl[11, 1], cap_txt, fontsize = 24, font = :bold, tellwidth = false)
    Makie.Label(ctrl[12, 1], stat_txt, fontsize = 14, color = :gray40, tellwidth = false)
    Makie.rowgap!(ctrl, 10)
    Makie.colsize!(figC.layout, 1, Makie.Fixed(260))

    # le menu complémentaire dépend du pari choisi
    Makie.on(side_menu.selection) do s
        opt_menu.options[] = s == "Pass line" ? ["Point seul", "+ Come"] :
                                                ["Point seul", "+ Don't come"]
        opt_menu.i_selected[] = 1
    end

    # ---------- panneau de droite : affichage ----------
    right = figC[1, 2] = Makie.GridLayout()
    Makie.Label(right[1, 1], "Dernier lancer (come-out)", fontsize = 14, color = :gray40)
    Makie.Label(right[2, 1], roll_txt, fontsize = 90, font = :bold)
    Makie.Label(right[3, 1], res_txt, fontsize = 22, color = res_col)

    ax = Makie.Axis(right[4, 1], title = "Évolution du capital",
              xlabel = "Partie", ylabel = "Capital")
    Makie.hlines!(ax, [capital0], color = :gray, linestyle = :dash)
    Makie.lines!(ax, pts, color = :steelblue, linewidth = 2)
    Makie.scatter!(ax, pts, color = cols, markersize = 10, strokewidth = 1.5, strokecolor = :white)

    Makie.Label(right[5, 1], log_txt, fontsize = 13, font = :regular,
          halign = :left, justification = :left, tellwidth = false)
    Makie.rowsize!(right, 4, Makie.Relative(0.55))

    # ---------- logique ----------
    signe(x) = x > 0 ? "+$x" : string(x)

    function jouer!()
        b = tryparse(Int, bet_box.stored_string[])
        if b === nothing || b <= 0
            res_txt[] = "Mise invalide"; res_col[] = :red
            return false
        end
        if gamer.capital < b
            res_txt[] = "Capital insuffisant : réinitialise la partie"; res_col[] = :red
            return false
        end
        gamer.bet = b
        opt = opt_menu.i_selected[] - 1            # 0 = point seul, 1 = avec come
        jeu = side_menu.i_selected[] == 1 ? passline : dontpass
        _, r = jeu(craps, gamer, opt)

        n_parties[] += 1
        r.gain > 0 && (n_wins[] += 1)
        push!(pts[], Makie.Point2f(n_parties[], gamer.capital))
        push!(cols[], r.gain > 0 ? :seagreen : (r.gain < 0 ? :crimson : :gray))

        roll_txt[] = string(r.sumd)
        res_txt[]  = "$(strip(r.res))  ($(signe(r.gain)))"
        res_col[]  = r.gain > 0 ? :seagreen : (r.gain < 0 ? :crimson : :gray40)

        pushfirst!(log_lines, "#$(n_parties[])  [$(r.sumd)]  $(signe(r.gain))  $(strip(r.res))")
        length(log_lines) > 6 && pop!(log_lines)
        return true
    end

    function rafraichir!()
        notify(cols)
        notify(pts)
        Makie.autolimits!(ax)
        cap_txt[]  = "Capital : $(gamer.capital)"
        stat_txt[] = "Parties : $(n_parties[]) | Victoires : $(n_wins[])"
        log_txt[]  = join(log_lines, "\n")
    end

    Makie.on(btn_roll.clicks) do _
        jouer!()
        rafraichir!()
    end

    Makie.on(btn_100.clicks) do _
        for _ in 1:100
            jouer!() || break
        end
        rafraichir!()
    end

    Makie.on(btn_reset.clicks) do _
        gamer.capital = capital0
        n_parties[] = 0
        n_wins[] = 0
        empty!(log_lines)
        empty!(pts[]);  push!(pts[], Makie.Point2f(0, capital0))
        empty!(cols[]); push!(cols[], :gray)
        roll_txt[] = "-"
        res_txt[]  = "Choisis ton pari, puis clique sur Lancer"
        res_col[]  = :gray40
        rafraichir!()
    end
    return figC
end

#%% code id=51e2d4
WGLMakie.activate!()
figC = craps_app()
display(figC)

# ╔═╡ Slate.config · per-notebook settings (Settings panel)
#   docid = 94ba17ce-80e2-4afd-8610-97f415bfc05f
#   format = 2
# ╚═╡
