* Adapted from Analog Circuits SKY130. analogtobi_2786, core. See docs/blocks.md.
.subckt blk_at_2786 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 vb1 n10 n11 vss ${nmos} ${width}
${prefix}3 n11 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n8 vdd vdd ${pmos} ${mir}
R8 vdd n12 10k
R9 n8 vss 10k
${prefix}10 n8 n8 n12 vdd ${pmos} ${mir}
${prefix}11 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}12 n9 vclk2 n10 vss ${nmos} ${width}
C13 n10 vout1 1p
C14 n9 vss 1p
.ends blk_at_2786
