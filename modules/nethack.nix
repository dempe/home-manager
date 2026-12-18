{ ... }:

{
  home.file = {
    ".nethackrc".text = ''
      SYMBOLS=S_boulder:0,S_corr:#,S_litcorr:#
      OPTIONS=windowtype:curses
      OPTIONS=align_message:bottom,align_status:right
      OPTIONS=autopickup:false
      OPTIONS=autoquiver:true
      OPTIONS=clicklook:true
      OPTIONS=hitpointbar:true
      OPTIONS=statushilites:true
      OPTIONS=disclose:yi ya yv yg yc
      CATNAME=Sombra
      DOGNAME=Ole Yeller
      OPTIONS=hilite_pet
      OPTIONS=hilite_pile
      OPTIONS=lit_corridor:true
      OPTIONS=menustyle:partial

      # Character
      #OPTIONS=name:Alrúna
      #OPTIONS=role:valkyrie
      #OPTIONS=race:human
      #OPTIONS=align:random

      OPTIONS=perm_invent:true
      #OPTIONS=petattr:t
      OPTIONS=pettype:cat
      OPTIONS=pickup_burden:Stressed
      OPTIONS=runmode:walk
      OPTIONS=showexp:true
      OPTIONS=showrace:true
      OPTIONS=showscore:true
      OPTIONS=time:true
    '';
  };
}
