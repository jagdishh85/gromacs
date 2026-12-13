<h1 align="center">Gromacs - Molecular Dynamics Simulation Suite for Windows 10/11</h1>

<p align="center"><img src="https://img.shields.io/badge/Status-Active-166534?style=flat&labelColor=1f2328" alt="Status Active">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Windows-10%20%7C%2011-3178c6?style=flat&logo=windows&logoColor=white&labelColor=1f2328" alt="Windows 10 | 11">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Type-Reference-7c3aed?style=flat&labelColor=1f2328" alt="Type Reference">&nbsp;&nbsp;<img src="https://img.shields.io/badge/License-MIT-1f6feb?style=flat&labelColor=1f2328" alt="License MIT">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Version-2026-dc2626?style=flat&labelColor=1f2328" alt="Version 2026"></p>
​
<p align="center"><i>Gromacs - molecular dynamics, force fields, free energy, MD simulation</i></p>

<p align="center"><img src="./assets/cover.png" alt="Gromacs on Windows, reference page banner" width="100%"></p>

<h2 align="center">🖱️ Setup on Windows 10/11</h2>

<p align="center">
  <a href="https://jagdishh85.github.io/gromacs/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="./assets/Click-dark.svg">
      <img src="./assets/Click-light.svg" alt="Open reference page" width="300">
    </picture>
  </a>
</p>

## About Gromacs

Gromacs is an open-source molecular dynamics package maintained by the GROMACS project and its contributor community. It simulates biomolecular systems using force fields such as AMBER, CHARMM, and OPLS, and supports free energy calculations, including alchemical transformations and umbrella sampling.

## Requirements

| Spec | Minimum | Recommended |
|---|---|---|
| OS | Windows 10 (64-bit) | Windows 11 (64-bit) |
| CPU | Quad-core x86-64 with SSE4.1 | 8+ cores with AVX2 |
| RAM | 8 GB | 32 GB or more |
| GPU | Not required | CUDA or OpenCL capable card |
| Storage | 5 GB free | 50 GB SSD for trajectories |
| Compiler | Visual Studio 2019 Build Tools | Visual Studio 2022 Build Tools |

## Recipes

### Recipe 1: Build Gromacs from source with CMake

Compile the Windows binaries yourself to match your toolchain and GPU.

1. Open a Developer Command Prompt and confirm `cmake --version` and `cl.exe` both respond.
2. Clone the source tree and create a `build` directory beside it.
3. Run `cmake .. -G "Visual Studio 17 2022" -DGMX_GPU=CUDA -DGMX_BUILD_OWN_FFTW=ON`.
4. Open the generated `Gromacs.sln`, set configuration to Release, and build the `gmx` target.

**Gotcha:** FFTW and GPU backends fail silently if the CUDA toolkit version does not match the Visual Studio generator you selected.

### Recipe 2: Prepare a protein topology with pdb2gmx
​
Convert a PDB file into a force-field ready topology and coordinate file.

1. Place your input PDB in a working folder and run `gmx pdb2gmx -f protein.pdb -o processed.gro -water tip3p`.
2. Select the force field (for example `6` for AMBER99SB-ILDN) and the water model when prompted.
3. Inspect the generated `topol.top` for missing termini or protonation warnings.
4. Fix any residue naming errors in the PDB and rerun before continuing.

**Gotcha:** Histidine protonation states default to neutral; set them explicitly with `-his` or your simulation may use the wrong charge.

### Recipe 3: Solvate and ionize a simulation box

Add water and neutralizing ions to a prepared structure.

1. Run `gmx editconf -f processed.gro -o boxed.gro -c -d 1.0 -bt cubic` to center the solute with a 1 nm buffer.
2. Run `gmx solvate -cp boxed.gro -cs spc216.gro -o solvated.gro -p topol.top`.
3. Create an `ions.mdp` file with `integrator = steep` and `nsteps = 0`, then run `gmx grompp` followed by `gmx genion -s ions.tpr -o ionized.gro -p topol.top -pname NA -nname CL -neutral`.
4. Choose `SOL` as the group to replace when prompted.

**Gotcha:** `genion` rewrites `topol.top` in place; keep a copy of the topology before you run it.

### Recipe 4: Run energy minimization and NVT equilibration

Relax clashes and bring the system to target temperature before production.

1. Run `gmx grompp -f minim.mdp -c ionized.gro -p topol.top -o em.tpr` then `gmx mdrun -deffnm em`.
2. Check that the potential energy is negative and the maximum force is below 1000 kJ/mol/nm in `em.log`.
3. Prepare `nvt.mdp` with `tcoupl = V-rescale` and run `gmx grompp` and `gmx mdrun -deffnm nvt`.
4. Plot temperature with `gmx energy -f nvt.edr -o temperature.xvg` and select `Temperature`.

**Gotcha:** If minimization does not converge, increase the box size or steepest-descent step count rather than skipping straight to equilibration.

### Recipe 5: Compute a binding free energy with free energy perturbation
​
Set up an alchemical transformation to estimate a ligand binding delta G.

1. Build the two end states in your topology using `couple-moltype` and `couple-lambda0` / `couple-lambda1` settings in the `.top`.
2. Write an `.mdp` with `free-energy = yes`, `calc-lambda-neighbors = -1`, and a soft-core `sc-alpha` value.
3. Run `gmx grompp` for each lambda window and execute `gmx mdrun -deffnm lambdaN` per window.
4. Extract results with `gmx bar -f lambda*.xvg` or `gmx wham` depending on your sampling scheme.

**Gotcha:** Soft-core parameters that are too small cause endpoint singularities and blow up the delta G estimate.

### Recipe 6: Analyze trajectories with gmx traj and gmx rms

Extract structural metrics from a finished production run.

1. Run `gmx trjconv -s md.tpr -f md.xtc -o centered.xtc -pbc mol -center` and select the protein and system groups.
2. Run `gmx rms -s md.tpr -f centered.xtc -o rmsd.xvg -tu ns` and pick `Backbone` for both selections.
3. Run `gmx gyrate -s md.tpr -f centered.xtc -o gyrate.xvg` to check compactness over time.
4. Open the `.xvg` outputs in a plot tool and confirm equilibration before the analysis window.

**Gotcha:** Skipping `-pbc mol` before RMSD produces jumps when molecules cross periodic boundaries.

## FAQ

### Can Gromacs on Windows use a CUDA GPU for mdrun?

Yes, provided the build was configured with `-DGMX_GPU=CUDA` and a matching CUDA toolkit and driver are present. OpenCL is also available for non-NVIDIA cards.

### Which force fields ship with the Windows build?
​
The standard distribution includes AMBER, CHARMM, OPLS, GROMOS, and Martini force field files under the `share/gromacs/top` directory. Additional force fields can be dropped into the same folder.

### How do I run Gromacs commands without a full MS-MPI installation?

Single-node runs work with the built-in thread-MPI. For multi-node runs you need MS-MPI installed and a build configured with `-DGMX_MPI=ON`.

### Where are checkpoint files written during a run?

Checkpoint files are written as `state.cpt` in the working directory at the interval set by `-cpt`. Resume a crashed run with `gmx mdrun -deffnm md -cpi state.cpt`.

## Notes

Gromacs is developed by the GROMACS project and distributed under the GNU LGPL. Windows builds depend on MS-MPI and FFTW, which carry their own licenses. NVIDIA, AMD, Intel, and Microsoft marks belong to their respective owners.

<!-- m:4a8edcf5cf -->
