{...}: {
  homeManager.modules.tex = {pkgs, ...}: let
    combined_tex = pkgs.texlive.combine {
      inherit
        (pkgs.texlive)
        scheme-full
        #collection-fontsrecommended
        #collection-fontsextra
        #dvisvgm
        #dvipng # for preview and export as html
        #wrapfig
        #amsmath
        #ulem
        #hyperref
        #capt-of
        #biber
        #exam
        #qcircuit
        #xypic
        #multirow
        #bbm
        #tabularray
        ;
      #(setq org-latex-compiler "lualatex")
      #(setq org-preview-latex-default-process 'dvisvgm)
    };
  in {
    home.packages = with pkgs; [
      #combined_tex
      texliveFull

      # LSPs
      texlab
      # ltex-ls-plus # Grammar #unstable
    ];
  };
}
