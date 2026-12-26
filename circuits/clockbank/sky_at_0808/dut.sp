* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0808 ib1 vb1 vb2 vb3 vclk1 vclk2 vclk3 vdd vout1 vss
${prefix}1 n13 vclk3 vss vss ${nmos} ${width}
${prefix}2 n12 vclk2 vss vss ${nmos} ${width}
${prefix}3 n13 vclk2 vout1 vss ${nmos} ${width}
${prefix}4 n11 vclk3 n12 vss ${nmos} ${width}
${prefix}5 vout1 n18 n15 vss ${nmos} ${width}
${prefix}6 n18 vout1 n17 vss ${nmos} ${width}
${prefix}7 n15 n21 n14 vss ${nmos} ${width}
${prefix}8 n17 vss n14 vss ${nmos} ${width}
${prefix}9 n14 vclk1 vss vss ${nmos} ${width}
${prefix}10 n10 n11 ib1 vss ${nmos} ${width}
${prefix}11 n16 vss ib1 vss ${nmos} ${width}
${prefix}12 n21 vb2 n19 vss ${nmos} ${width}
${prefix}13 n22 vb2 n20 vss ${nmos} ${width}
${prefix}14 n19 n22 vss vss ${nmos} ${width}
${prefix}15 n20 n22 vss vss ${nmos} ${width}
C16 n12 n13 1p
C17 n11 vout1 1p
C18 n11 n21 1p
${prefix}19 n17 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n15 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 vout1 n18 vdd vdd ${pmos} ${mir}
${prefix}23 n18 vout1 vdd vdd ${pmos} ${mir}
${prefix}24 n18 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}26 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}27 n21 vb1 n10 vdd ${pmos} ${mir}
${prefix}28 n22 vb1 n16 vdd ${pmos} ${mir}
.ends sky_at_0808
