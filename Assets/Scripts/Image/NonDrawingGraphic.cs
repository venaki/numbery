using UnityEngine;
using UnityEngine.UI;

namespace Drone3
{
    // https://answers.unity.com/questions/1091618/ui-panel-without-image-component-as-raycast-target.html
    [RequireComponent(typeof(CanvasRenderer))]
    public class NonDrawingGraphic : Graphic
    {
        // In some Unity versions UIBehaviour does not expose a virtual Reset().
        // Define a plain Reset() message (no override) for editor-time initialization.
        protected void Reset()
        {
            // Ensure CanvasRenderer exists when the component is added
            if (GetComponent<CanvasRenderer>() == null)
                gameObject.AddComponent<CanvasRenderer>();
        }

        protected override void OnEnable()
        {
            base.OnEnable();
            if (GetComponent<CanvasRenderer>() == null)
                gameObject.AddComponent<CanvasRenderer>();
        }

        public override void SetMaterialDirty() {}
        public override void SetVerticesDirty() {}

        protected override void OnPopulateMesh(VertexHelper vh)
        {
            vh.Clear();
        }
    }
}
