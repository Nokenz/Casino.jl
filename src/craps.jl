mutable struct CrapsGamer <: AbstractGamer
    capital :: Int
    bet :: Int
end

mutable struct ResultatCraps <: AbstractGame
    gain::Int
    sumd::Int 
    res::String 
end

struct CrapsGame <: AbstractGame 
end


function Base.rand(craps:: CrapsGame)
dice=rand(1:6, 2)
 return dice[1] + dice[2]
return sumd
end

function pointingame( craps::CrapsGame, gamer::AbstractGamer, point::Int)
    b=rand(craps)
    while (b!=7) && (b!=point)
        b=rand(craps)
    end
    if(b==point) 
        return gamer.bet, "gagné au point"
    else
        return -gamer.bet, "perdu au point ->7"
    end
end

function dontpointingame( craps::CrapsGame, gamer::AbstractGamer, point::Int)
    b=rand(craps)
    while (b!=7) && (b!=point)
        b=rand(craps)
    end
    if(b==7) 
        return gamer.bet, "gagné au point"
    else
        return -gamer.bet, "perdu au point ->7"
    end
end

#come apres un pass line
function come(craps::CrapsGame, gamer:: AbstractGamer, point::Int, res) 
comepoint=0
passdone=false
comedone=false
b=rand(craps)
gain=0
    if(b==7) || (b==11)
        gain=gain+gamer.bet
        res= res* "gagné sur come bet "
        comedone=true
    elseif (b==2)|| (b==3)||(b==12)
        #preds la mise
        gain =gain -gamer.bet
        res=res* "perdu sur come bet "
        comedone=true
    else
         #jeu sur le point
        comepoint=b
    end
    
    #gerer pass line et don't pass au point
    #pass line
    if (b==point)
        gain=gain+ gamer.bet
        res=res* "gagné au pass line "
        passdone=true
    elseif (b==7)
        gain= gain -gamer.bet
        res=res* "perdu au pass line "
        passdone=true
    end

    while !(passdone &&comedone)
       b=rand(craps)
       if (!passdone)
            if(b==point)
                gain =gain+ gamer.bet
                res=res*"pass line gagné au point "
                passdone=true
            elseif(b==7)
                gain= gain -gamer.bet
                res=res* "pass line perdu au point "
                passdone=true
            end
        end
        if(!comedone)
            if(b==comepoint)
                gain= gain+gamer.bet
                res=res* "gagné au point sur come bet "
                comedone=true
            elseif(b==7)
                gain=gain -gamer.bet
                res=res* "perdu au point sur come bet "
                comedone=true
            end
        end
    end
    return gain, res
end

function dontcome(craps::CrapsGame, gamer:: AbstractGamer, point::Int, res)
dcomepoint=0
dcomedone=false
dpassdone=false
b=rand(craps)
gain=0
if(b==7) || (b==11)
    gain=gain -gamer.bet
    res=res*"perdu dont come "
    dcomedone=true
elseif (b==2)|| (b==3)
    gain=gain+ gamer.bet
    res=res*"gagné dont come "
    dcomedone=true
elseif(b==12)
    #reprends ta mise
    res=res*"reprends ta mise, fin de manche "
    dcomedone=true
else
   #jeu sur le point dcomepoint
    dcomepoint=b
end

if (b==point)
    gain=gain- gamer.bet
    res=res* "perdu au don't pass "
    dpassdone=true
elseif (b==7)
    gain= gain +gamer.bet
    res=res* "gagné au don't pass "
    dpassdone=true
end

while !(dcomedone && dpassdone)
    b=rand(craps)
    if(!dpassdone)
        if(b==point)
            gain=gain -gamer.bet
            res=res*"don't pass perdu au point"
            dpassdone=true
        elseif (b==7)
            gain=gain+gamer.bet
            res=res*"don't pass gagné au point->7"
            dpassdone=true
        end
    end
        if(!dcomedone)
            if(b==dcomepoint)
                gain= gain-gamer.bet
                res=res* "perds au point sur don't come bet "
                dcomedone=true
            elseif(b==7)
                gain=gain +gamer.bet
                res=res* "gagne au point sur don't come bet "
                dcomedone=true
            end
        end
    end

return gain, res
end

function passline(craps::CrapsGame, gamer:: AbstractGamer,opt::Int)
a=rand(craps)
res=" "
gain=0
if(a==7) || (a==11)
    #gamer.capital = gamer.capital + gamer.bet #puisqu'on a pas enlevé la mise avant
    gain=gain+gamer.bet
    res=res* "gagné au pass line"
elseif (a==2)|| (a==3)||(a==12)
    #gamer.capital= gamer.capital - gamer.bet
    gain= gain-gamer.bet
    res=res* "perdu au pass line"
else
    #jeu sur le point
    res= " "  
    point =a
    if (opt==1)
        gain, res = come(craps, gamer, point, res)
    elseif (opt==0)
        gain, res = pointingame(craps, gamer, point)
    else
        error("veuillez entrer 0 ou 1 pour jouer")
    end
    end
    gamer.capital = gamer.capital+ gain
    return gamer, ResultatCraps(gain,a, res)
end

#A REFAIRE COMME PASS LINE
#même fonctionnement que passLine en inversé 
function dontpass(craps::CrapsGame, gamer:: AbstractGamer, opt::Int)  #pari don't pass
a=rand(craps)
gain=0
res=" "
    if(a==7) || (a==11)
    #perds la mise
    gain=gain -gamer.bet
    res= res* "perdu "
elseif (a==2)|| (a==3)
    #gagne ce que tu as mise
    gain=gain+ gamer.bet
    res="gagné "
elseif(a==12)
    #reprends la mise
    res="fin de manche "
else
    #joue sur le point
    res= " "  
    point = a
    if (opt==1)
        gain ,res = dontcome(craps, gamer, point, res)
    elseif (opt==0) 
        gain, res = dontpointingame(craps, gamer, point)
    else
        error("veuillez entrer 0 ou 1 pour jouer")
    end
    end
    gamer.capital = gamer.capital+ gain
    return gamer, ResultatCraps(gain, a, res)
end

#pari proposition (chiffre precis) sur un lancer
function prop(x, gamer:: AbstractGamer)  
res="null"
s=readline()  
print("lancer= ",x)
if(x==s)
  #gagne ta mise 
  gamer.capital=gamer.capital+gamer.bet*30
  gain=gamer.bet*30
  res="gagné"
else
    gamer.capital=gamer.capital-gamer.bet
    gain=-gamer.bet
    res="perdu"
end
resultatc=ResultatCraps(gain, x, res)
return gamer, resultatc
end

