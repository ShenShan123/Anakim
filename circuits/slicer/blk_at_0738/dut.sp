* Adapted from Analog Circuits SKY130. analogtobi_0738, core. See docs/blocks.md.
.subckt blk_at_0738 ib1 vcont1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin1 ib1 vdd ${pmos} ${mir}
${prefix}2 n9 vin2 ib1 vdd ${pmos} ${mir}
${prefix}3 n8 vcont1 n7 vss ${nmos} ${width}
${prefix}4 vout1 n7 vss vss ${nmos} ${width}
${prefix}5 n7 n9 vss vss ${nmos} ${width}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
C7 vout1 n8 1p
R8 vdd vout1 10k
.ends blk_at_0738
