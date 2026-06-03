/* global d3, electronAPI */

let currentAst = null;
let svg = null;
let g = null;
let root = null;
let nodeId = 0;
let zoom = null;

function toHierarchy(node, label = 'AST') {
  if (node === null || node === undefined) {
    return { name: `${label}: null` };
  }

  if (Array.isArray(node)) {
    return {
      name: `${label} [${node.length}]`,
      children: node.map((child, index) => toHierarchy(child, `[${index}]`)),
    };
  }

  if (typeof node === 'object') {
    const nodeType = node.type ? String(node.type) : label;
    const children = [];
    Object.entries(node).forEach(([key, value]) => {
      if (key === 'type') return;
      if (value === undefined) return;
      if (typeof value === 'object' && value !== null) {
        children.push(toHierarchy(value, key));
      } else {
        children.push({ name: `${key}: ${String(value)}` });
      }
    });
    return { name: nodeType, children: children.length ? children : undefined };
  }

  return { name: `${label}: ${String(node)}` };
}

function fitToScreen(transition = true) {
  if (!svg || !root || !zoom) return;

  const container = document.getElementById('tree');
  const width = container.clientWidth;
  const height = container.clientHeight;

  let left = root;
  let right = root;
  let maxY = 0;

  root.eachBefore((node) => {
    if (node.x < left.x) left = node;
    if (node.x > right.x) right = node;
    if (node.y > maxY) maxY = node.y;
  });

  const dx = right.x - left.x + 80;
  const dy = maxY + 180; // Margen para las etiquetas a la derecha

  const scaleX = (width - 80) / dy;
  const scaleY = (height - 80) / dx;
  const scale = Math.min(scaleX, scaleY, 1.2); // Límite de escala máxima

  const translateX = 60; // Margen izquierdo
  const translateY = height / 2 - scale * (left.x + right.x) / 2;

  const targetTransform = d3.zoomIdentity.translate(translateX, translateY).scale(scale);

  if (transition) {
    svg.transition()
      .duration(400)
      .call(zoom.transform, targetTransform);
  } else {
    svg.call(zoom.transform, targetTransform);
  }
}

function renderAst(ast) {
  currentAst = ast;
  const container = document.getElementById('tree');
  d3.select(container).selectAll('*').remove();
  container.innerHTML = '';
  nodeId = 0;

  const width = container.clientWidth;
  const height = container.clientHeight;

  svg = d3.select(container)
    .append('svg')
    .attr('width', width)
    .attr('height', height)
    .attr('viewBox', [0, 0, width, height]);

  // Creamos el comportamiento de zoom
  zoom = d3.zoom()
    .scaleExtent([0.1, 8])
    .on('zoom', (event) => {
      g.attr('transform', event.transform);
    });

  svg.call(zoom)
     .on('dblclick.zoom', null); // Desactivar zoom al doble clic para que no interfiera con los clics rápidos

  g = svg.append('g');

  const hierarchy = d3.hierarchy(toHierarchy(ast));
  root = hierarchy;
  root.x0 = height / 2;
  root.y0 = 0;

  actualizar(root);
  fitToScreen(false); // Posicionamiento inicial sin transición
}

function actualizar(source) {
  const width = document.getElementById('tree').clientWidth;
  const height = document.getElementById('tree').clientHeight;
  const treeLayout = d3.tree().nodeSize([24, 180]);

  const nodes = root.descendants();
  const links = root.links();

  treeLayout(root);

  let left = root;
  let right = root;
  root.eachBefore((node) => {
    if (node.x < left.x) left = node;
    if (node.x > right.x) right = node;
  });

  const dx = right.x - left.x + 80;
  const dy = Math.max(300, root.height * 180 + 120);


  const node = g.selectAll('g.node').data(nodes, (d) => d.id || (d.id = ++nodeId));

  const nodeEnter = node.enter().append('g')
    .attr('class', 'node')
    .attr('transform', () => `translate(${source.y0},${source.x0})`)
    .on('click', (_event, d) => {
      if (d.children) {
        d._children = d.children;
        d.children = null;
      } else {
        d.children = d._children;
        d._children = null;
      }
      actualizar(d);
    });

  nodeEnter.append('circle').attr('r', 6);

  nodeEnter.append('text')
    .attr('dy', '0.32em')
    .attr('x', (d) => (d.children || d._children ? -12 : 12))
    .attr('text-anchor', (d) => (d.children || d._children ? 'end' : 'start'))
    .text((d) => d.data.name);

  const nodeUpdate = nodeEnter.merge(node);

  nodeUpdate.transition().duration(300)
    .attr('transform', (d) => `translate(${d.y},${d.x})`);

  node.exit().transition().duration(300)
    .attr('transform', () => `translate(${source.y},${source.x})`)
    .remove();

  const link = g.selectAll('path.link').data(links, (d) => d.target.id);

  const diagonal = d3.linkHorizontal().x((d) => d.y).y((d) => d.x);

  link.enter().insert('path', 'g')
    .attr('class', 'link')
    .attr('d', () => {
      const o = { x: source.x0, y: source.y0 };
      return diagonal({ source: o, target: o });
    })
    .merge(link)
    .transition().duration(300)
    .attr('d', diagonal);

  link.exit().transition().duration(300)
    .attr('d', () => {
      const o = { x: source.x, y: source.y };
      return diagonal({ source: o, target: o });
    })
    .remove();

  root.eachBefore((d) => {
    d.x0 = d.x;
    d.y0 = d.y;
  });
}

window.addEventListener('resize', () => {
  if (currentAst) {
    renderAst(currentAst);
  }
});

window.electronAPI.onAstData((ast) => {
  renderAst(ast);
});

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('zoom-in').addEventListener('click', () => {
    if (svg && zoom) {
      svg.transition().duration(250).call(zoom.scaleBy, 1.3);
    }
  });

  document.getElementById('zoom-out').addEventListener('click', () => {
    if (svg && zoom) {
      svg.transition().duration(250).call(zoom.scaleBy, 1 / 1.3);
    }
  });

  document.getElementById('zoom-reset').addEventListener('click', () => {
    fitToScreen(true);
  });
});
