* Adapted from Analog Circuits SKY130. analogtobi_2785, core. See docs/blocks.md.
.subckt blk_at_2785 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 vb1 n10 n11 vss ${nmos} ${width}
${prefix}3 n11 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n8 vdd vdd ${pmos} ${mir}
R8 n8 vss 10k
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}11 n9 vclk2 n10 vss ${nmos} ${width}
C12 n10 vout1 1p
C13 n9 vss 1p
.ends blk_at_2785
