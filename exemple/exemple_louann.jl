using Casino

#gains et mises a tester
craps=CrapsGame()
#sumd=rand(craps)  #come out lancer (1er de la manche)

joueur1=CrapsGamer(100,20)
joueur1, res = passline(craps,joueur1, 1)

#ResultatCraps()
joueur1, res= dontpass(craps,joueur1, 0)

#entrer le pari
print("insérez votre pari: ")
joueur1, res=prop(rand(craps),joueur1) #taper sur entrer 2 fois