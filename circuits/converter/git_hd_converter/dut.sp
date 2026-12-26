* Complementary CMOS control with a two-phase flying capacitor divider
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_converter a b out vdd vss
${prefix}h0_0 h0_6 h0_7 vdd vdd ${pmos} ${width}
${prefix}h0_1 vdd h0_8 h0_7 vdd ${pmos} ${width}
${prefix}h0_2 vdd h0_6 ad vdd ${pmos} ${width}
${prefix}h0_3 h0_8 a vdd vdd ${pmos} ${width}
${prefix}h0_4 h0_6 h0_7 vss vss ${nmos} ${width}
${prefix}h0_5 vss h0_8 h0_7 vss ${nmos} ${width}
${prefix}h0_6 vss h0_6 ad vss ${nmos} ${width}
${prefix}h0_7 h0_8 a vss vss ${nmos} ${width}
${prefix}h8_0 vss ad ab vss ${nmos} ${width}
${prefix}h8_1 vdd ad ab vdd ${pmos} ${width}
${prefix}h10_0 h10_6 h10_7 vdd vdd ${pmos} ${width}
${prefix}h10_1 vdd h10_8 h10_7 vdd ${pmos} ${width}
${prefix}h10_2 vdd h10_6 bd vdd ${pmos} ${width}
${prefix}h10_3 h10_8 b vdd vdd ${pmos} ${width}
${prefix}h10_4 h10_6 h10_7 vss vss ${nmos} ${width}
${prefix}h10_5 vss h10_8 h10_7 vss ${nmos} ${width}
${prefix}h10_6 vss h10_6 bd vss ${nmos} ${width}
${prefix}h10_7 h10_8 b vss vss ${nmos} ${width}
${prefix}h18_0 vss bd bb vss ${nmos} ${width}
${prefix}h18_1 vdd bd bb vdd ${pmos} ${width}
${prefix}t0n vdd ad top vss ${nmos} ${width}
${prefix}t0p vdd ab top vdd ${pmos} ${width}
${prefix}t1n bot ad out vss ${nmos} ${width}
${prefix}t1p bot ab out vdd ${pmos} ${width}
${prefix}t2n top bd out vss ${nmos} ${width}
${prefix}t2p top bb out vdd ${pmos} ${width}
${prefix}t3n bot bd vss vss ${nmos} ${width}
${prefix}t3p bot bb vss vdd ${pmos} ${width}
Cf top bot 'flypf*1p'
Co out vss 'outpf*1p'
.ends git_hd_converter
