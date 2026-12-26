* Adapted from Analog Circuits SKY130. analogtobi_2253, core. See docs/blocks.md.
.subckt blk_at_2253 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 n6 n13 vss vss ${nmos} ${width}
${prefix}3 n11 vref1 n10 vss ${nmos} ${width}
${prefix}4 n9 n12 n10 vss ${nmos} ${width}
${prefix}5 n10 n7 vss vss ${nmos} ${width}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n6 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 vb1 n8 vss vss ${nmos} ${width}
${prefix}12 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 n8 n12 10k
R15 vdd n12 10k
R16 vdd n8 10k
${prefix}17 n12 n8 vss vss ${nmos} ${width}
${prefix}18 n8 n8 vss vss ${nmos} ${width}
${prefix}19 vin1 n6 vout1 vout1 ${nmos} ${width}
R20 n9 vss 10k
R21 n12 vss 10k
R22 vout1 n12 10k
C23 vout1 n9 1p
.ends blk_at_2253
