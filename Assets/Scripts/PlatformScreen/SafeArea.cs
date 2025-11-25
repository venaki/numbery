using UnityEngine;

public class SafeArea : MonoBehaviour
{
    [Header("SafeArea는 Metal에만 적용중")]
    [SerializeField] SafeAreaData _safeAreaData;

    void Awake()
    {
        UpdateAnchorForSafeArea();
    }

    void UpdateAnchorForSafeArea()
    {
        // #if UNITY_IOS 를 사용할 경우 시뮬레이터에서 적용이 안됨
        if(UnityEngine.Device.SystemInfo.graphicsDeviceType == UnityEngine.Rendering.GraphicsDeviceType.Metal)
        {
            Rect safeArea = Screen.safeArea;
            Vector2 minAnchor = safeArea.position;
            Vector2 maxAnchor = minAnchor + safeArea.size;

            if (_safeAreaData != null)
            {
                minAnchor.y *= _safeAreaData.bottomAnchorRate;
                maxAnchor.y = Screen.height - (Screen.height - maxAnchor.y) * _safeAreaData.topAnchorRate;
            }

            minAnchor.x /= Screen.width;
            minAnchor.y /= Screen.height;
            maxAnchor.x /= Screen.width;
            maxAnchor.y /= Screen.height;

            RectTransform rectTrasnform = GetComponent<RectTransform>();
            rectTrasnform.anchorMin = minAnchor;
            rectTrasnform.anchorMax = maxAnchor;
        }
    }

    #if UNITY_EDITOR
    void Update()
    {
        UpdateAnchorForSafeArea();
    }
    #endif
}
