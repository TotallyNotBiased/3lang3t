{
  description = "Common Lisp (SBCL) development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      # Systems to support
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      
      # Helper function to generate attributes for each system
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      
      # Helper to instantiate nixpkgs for a specific system
      nixpkgsFor = system: import nixpkgs { inherit system; };
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgsFor system;
        in
        {
          default = pkgs.mkShell {
            # Packages available in the environment
            buildInputs = with pkgs; [
              sbcl                # Steel Bank Common Lisp
              rlwrap              # Readline wrapper for nicer REPL history/editing
              
              # Optional: Add libraries you know you need immediately
              # openssl 
              # sqlite
            ];

            # Environment variables
            shellHook = ''
              echo "Lisp Environment Loaded"
              echo "SBCL Version: $(sbcl --version)"
              
              # Ensure Quicklisp is accessible if you plan to install it locally
              # export CL_SOURCE_REGISTRY=$PWD/systems:
            '';
          };
        });
    };
}